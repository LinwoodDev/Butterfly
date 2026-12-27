import 'dart:math';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/dialogs/recognition/models.dart';
import 'package:butterfly/services/document_search.dart';
import 'package:butterfly/services/recognition/search_index.dart';
import 'package:butterfly/services/recognition/search_preferences.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/visualizer/element.dart';
import 'package:butterfly/visualizer/tool.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:keybinder/keybinder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'search_options.dart';

class SearchIntent extends Intent {
  const SearchIntent();
}

const searchShortcut = ShortcutDefinition(
  id: 'search',
  intent: SearchIntent(),
  defaultActivator: SingleActivator(LogicalKeyboardKey.keyK, control: true),
);

class _Search {
  final String query;
  final DocumentLoaded state;
  final SearchOptions options;
  final Future<SearchResults> results;

  _Search(this.query, this.state, this.options, this.results);

  List<DocumentMatch> merge(SearchResults results, HandwritingIndex index) =>
      results.merge(
        options.mode == IndexMode.disabled ? const [] : index.lines,
      );
}

class SearchButton extends StatefulWidget {
  final SearchController controller;
  final Widget Function(BuildContext context, Widget searchButton)?
  anchorBuilder;
  final OutlinedBorder? viewShape;
  final bool? isFullScreen;

  const SearchButton({
    super.key,
    required this.controller,
    this.anchorBuilder,
    this.viewShape,
    this.isFullScreen,
  });

  @override
  State<SearchButton> createState() => _SearchButtonState();
}

class _SearchButtonState extends State<SearchButton> {
  _Search? _search;

  _Search _getSearch(DocumentBloc bloc, DocumentLoaded state, String query) {
    final options = SearchPreferences.instance.value;
    final last = _search;
    if (last != null &&
        last.query == query &&
        identical(last.state, state) &&
        last.options == options) {
      return last;
    }
    late final _Search search;
    final results = Future<SearchResults>.delayed(
      const Duration(milliseconds: 150),
      () {
        if (!mounted ||
            !widget.controller.isOpen ||
            _search != search ||
            widget.controller.text.trim() != query) {
          return SearchResults(query, options);
        }
        final indexedText = <String>[];
        if (options.mode != IndexMode.disabled) {
          final index = bloc.handwritingIndex;
          index.request();
          indexedText.addAll(index.lines.map((l) => l.text));
        }
        return searchDocument(
          state.data.setInfo(state.info),
          state.pageName,
          state.page,
          query,
          options,
          indexedText,
        );
      },
    );
    search = _Search(query, state, options, results);
    return _search = search;
  }

  void _openResult(DocumentMatch match) {
    final bloc = context.read<DocumentBloc>();
    final state = bloc.state;
    if (!widget.controller.isOpen || state is! DocumentLoaded) return;
    widget.controller.closeView(null);

    final first = match.parts.first;
    if (first.line != null || match.parts.length > 1) {
      final renderer = bloc.editorController.rendererCubit;
      final areas = [
        for (final part in match.parts)
          if (part.result case ElementResult(:final element)
              when first.page == state.pageName)
            renderer.getRenderer(element)?.expandedRect ?? part.bounds!
          else
            part.bounds!,
      ];
      final bounds = areas.reduce((a, b) => a.expandToInclude(b));
      final viewport = renderer.state.cameraViewport;
      final size = viewport.viewportSize ?? viewport.toRealSize();
      final transform = bloc.transformCubit.state;
      final rect = transform.globalToLocalRect(bounds);
      final fit = size.isEmpty || rect.size.longestSide == 0
          ? 1.0
          : min(
              1.0,
              .8 *
                  min(
                    size.width / max(rect.width, 1),
                    size.height / max(rect.height, 1),
                  ),
            );
      final camera = transform.withSize(
        transform.size * fit,
        Offset.zero,
        bloc.transformCubit.zoomLimits,
      );
      final position =
          bounds.center - camera.localToGlobalDelta(size.center(Offset.zero));
      bloc.handwritingIndex.highlightAll(first.page!, areas);
      bloc.add(
        PageChanged(
          first.page!,
          position: Point(position.dx, position.dy),
          zoom: camera.size,
        ),
      );
      return;
    }

    bloc.handwritingIndex.clearHighlights();
    final result = first.result!;
    if (result is ToolResult) {
      if (result.index < 0 || result.index >= state.info.tools.length) return;
      final controller = bloc.editorController;
      controller.toolCubit.resetSelection();
      controller.toolCubit.changeTool(
        controller,
        bloc,
        index: result.index,
        context: context,
      );
      return;
    }
    final page = result.getPage();
    if (page != null) {
      bloc.add(
        PageChanged(
          page,
          position: result.getPosition(),
          zoom: result is WaypointResult ? result.waypoint.scale : null,
        ),
      );
    }
  }

  Future<void> _submit(DocumentBloc bloc) async {
    final query = widget.controller.text.trim();
    final state = bloc.state;
    if (query.isEmpty || state is! DocumentLoaded) return;
    final search = _getSearch(bloc, state, query);
    final SearchResults results;
    try {
      results = await search.results;
    } catch (_) {
      return;
    }
    if (!mounted ||
        !widget.controller.isOpen ||
        _search != search ||
        widget.controller.text.trim() != query) {
      return;
    }
    final first = search.merge(results, bloc.handwritingIndex).firstOrNull;
    if (first != null) _openResult(first);
  }

  PhosphorIconData _getIcon(SearchResult item) => switch (item) {
    ElementResult e => e.element.icon(),
    WaypointResult _ => PhosphorIconsLight.mapPin,
    AreaResult _ => PhosphorIconsLight.selection,
    PageResult _ => PhosphorIconsLight.book,
    ToolResult e => e.tool.icon(),
  };

  String _getLocalizedName(SearchResult item, BuildContext context) =>
      switch (item) {
        ElementResult e => e.element.getLocalizedName(context),
        WaypointResult _ => AppLocalizations.of(context).waypoint,
        AreaResult _ => AppLocalizations.of(context).area,
        PageResult _ => AppLocalizations.of(context).page,
        ToolResult _ => AppLocalizations.of(context).tool,
      };

  Widget _buildResult(BuildContext context, DocumentMatch match) {
    final colors = ColorScheme.of(context);
    final loc = AppLocalizations.of(context);
    final first = match.parts.first;
    final result = first.result;
    final page = first.page;
    final pageName = page == null ? '' : NoteData.getPageNameFromRealName(page);
    final subtitle = [
      if (result == null)
        loc.handwriting
      else
        _getLocalizedName(result, context),
      if (match.errors > 0) loc.searchSimilarity(match.similarity),
      if (page != null && result is! PageResult)
        pageName.isEmpty ? loc.untitled : pageName,
    ].join(' · ');
    final spans = <TextSpan>[];
    final emphasis = TextStyle(
      fontWeight: FontWeight.bold,
      color: colors.primary,
    );
    for (final part in match.parts) {
      final text = part.text;
      final hits = part.hits.values.toList()
        ..sort((a, b) => a.start.compareTo(b.start));
      if (spans.isNotEmpty) spans.add(const TextSpan(text: ' · '));
      var cursor = 0;
      for (final hit in hits) {
        final gap = hit.start - cursor;
        if (gap > 48 || (match.parts.length > 1 && gap > 12)) {
          spans.add(const TextSpan(text: '…'));
          cursor = hit.start - (match.parts.length > 1 ? 8 : 32);
        }
        if (hit.start > cursor) {
          spans.add(TextSpan(text: text.substring(cursor, hit.start)));
        }
        spans.add(
          TextSpan(text: text.substring(hit.start, hit.end), style: emphasis),
        );
        cursor = hit.end;
      }
      final end = min(text.length, cursor + (match.parts.length > 1 ? 8 : 160));
      if (end > cursor) spans.add(TextSpan(text: text.substring(cursor, end)));
      if (end < text.length) spans.add(const TextSpan(text: '…'));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: PhosphorIcon(
            result == null ? PhosphorIconsLight.pen : _getIcon(result),
            size: 20,
            color: colors.onPrimaryContainer,
          ),
        ),
        title: Text.rich(
          TextSpan(children: spans),
          textDirection: Bidi.startsWithRtl(first.text)
              ? TextDirection.rtl
              : null,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: PhosphorIcon(
          PhosphorIconsLight.arrowUpRight,
          size: 18,
          color: colors.onSurfaceVariant,
        ),
        onTap: () => _openResult(match),
      ),
    );
  }

  Widget _status(BuildContext context, HandwritingIndex index) {
    final loc = AppLocalizations.of(context);
    if (index.busy) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              index.total > 0
                  ? '${loc.searchIndexing} · ${index.completed} / ${index.total}'
                  : loc.searchIndexing,
              style: TextTheme.of(context).bodySmall,
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: index.total == 0 ? null : index.completed / index.total,
            ),
          ],
        ),
      );
    }
    if (index.noModel || index.failed) {
      return ListTile(
        dense: true,
        leading: Icon(
          index.noModel
              ? PhosphorIconsLight.pen
              : PhosphorIconsLight.warningCircle,
        ),
        title: Text(
          index.noModel ? loc.searchModelNeeded : loc.searchIndexFailed,
        ),
        trailing: TextButton(
          onPressed: () async {
            if (index.noModel) await showRecognitionModelsDialog(context);
            if (context.mounted) index.request(retry: true);
          },
          child: Text(index.noModel ? loc.manage : loc.refresh),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _results(BuildContext context, DocumentBloc bloc, String query) {
    final state = bloc.state;
    if (state is! DocumentLoaded) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context);
    final index = bloc.handwritingIndex;
    final search = _getSearch(bloc, state, query);
    return FutureBuilder<SearchResults>(
      future: search.results,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return _SearchMessage(
            icon: PhosphorIconsLight.warningCircle,
            title: loc.searchFailed,
            message: loc.searchFailedHelp,
          );
        }
        final results = search.merge(snapshot.requireData, index);
        final showInk = search.options.mode != IndexMode.disabled;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showInk) _status(context, index),
              for (final result in results) _buildResult(context, result),
              if (results.isEmpty && !(showInk && index.busy))
                _SearchMessage(
                  icon: PhosphorIconsLight.magnifyingGlass,
                  title: loc.searchNoResults,
                  message: loc.searchNoResultsHelp,
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DocumentBloc>();
    final loc = AppLocalizations.of(context);
    return SearchAnchor(
      searchController: widget.controller,
      viewShape: widget.viewShape,
      isFullScreen: widget.isFullScreen,
      viewHintText: loc.searchDocument,
      viewConstraints: const BoxConstraints(
        minWidth: 400,
        maxWidth: 560,
        maxHeight: 480,
      ),
      shrinkWrap: true,
      textInputAction: TextInputAction.search,
      viewTrailing: [
        ValueListenableBuilder(
          valueListenable: widget.controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: widget.controller.clear,
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  icon: const Icon(PhosphorIconsLight.x),
                ),
        ),
        IconButton(
          icon: const Icon(PhosphorIconsLight.slidersHorizontal),
          tooltip: loc.searchOptions,
          onPressed: () => showSearchOptions(context),
        ),
      ],
      viewOnClose: () => _search = null,
      viewOnOpen: () {
        _search = null;
      },
      viewOnSubmitted: (_) => _submit(bloc),
      builder: (BuildContext context, SearchController controller) {
        final searchButton = Actions(
          actions: {
            SearchIntent: CallbackAction<SearchIntent>(
              onInvoke: (_) {
                controller.openView();
                return null;
              },
            ),
          },
          child: IconButton(
            icon: const Icon(PhosphorIconsLight.magnifyingGlass),
            tooltip: loc.search,
            onPressed: controller.openView,
          ),
        );
        return widget.anchorBuilder?.call(context, searchButton) ??
            searchButton;
      },
      suggestionsBuilder: (context, controller) {
        final query = controller.text.trim();
        if (query.isEmpty) {
          _search = null;
          return [
            _SearchMessage(
              icon: PhosphorIconsLight.magnifyingGlass,
              title: loc.searchDocument,
              message: loc.searchDocumentHelp,
            ),
          ];
        }
        return [
          ListenableBuilder(
            listenable: Listenable.merge([
              SearchPreferences.instance,
              bloc.handwritingIndex,
            ]),
            builder: (context, _) => _results(context, bloc, query),
          ),
        ];
      },
    );
  }
}

class _SearchMessage extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String message;

  const _SearchMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.of(context);
    final text = TextTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 32, color: colors.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(title, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            message,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
