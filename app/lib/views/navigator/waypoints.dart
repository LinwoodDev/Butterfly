import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/handlers/handler.dart' show editPdfPage;
import 'package:butterfly/helpers/point.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/widgets/search.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../cubits/transform.dart';
import '../../dialogs/delete.dart';
import '../../widgets/editable_list_tile.dart';
import '../../widgets/reorderable_list_item.dart';

String? _validateWaypointName(
  BuildContext context,
  String? name, {
  String? oldName,
}) {
  if (name == null || name.trim().isEmpty) {
    return LeapLocalizations.of(context).shouldNotEmpty;
  }
  if (name != oldName &&
      context.read<DocumentBloc>().state.page?.getWaypointByName(name) !=
          null) {
    return LeapLocalizations.of(context).alreadyExists;
  }
  return null;
}

class WaypointsView extends StatefulWidget {
  final VoidCallback? onNavigate;

  const WaypointsView({super.key, this.onNavigate});

  @override
  State<WaypointsView> createState() => _WaypointsViewState();
}

class _WaypointsViewState extends State<WaypointsView> {
  final TextEditingController _searchController = .new();
  DocumentPage? _page;
  Future<List<PdfCommentWaypoint>>? _comments;

  Widget _pdfComments(DocumentLoadSuccess state) {
    if (!identical(_page, state.page)) {
      _page = state.page;
      _comments = PdfRenderer.commentWaypoints(
        state.data,
        state.assetService,
        state.page.content.whereType<PdfElement>(),
        state.page.areas,
      );
    }
    final bloc = context.read<DocumentBloc>();
    final query = _searchController.text.trim().toLowerCase();
    void navigate(PdfCommentWaypoint comment) {
      final point = searchResultPosition(
        WaypointResult(comment, state.pageName),
        bloc.editorController,
        state.pageName,
      )!;
      bloc.transformCubit.teleport(point.toOffset());
      bloc.bake();
      widget.onNavigate?.call();
    }

    return FutureBuilder(
      future: _comments,
      builder: (context, snapshot) => Column(
        children: [
          if (snapshot.connectionState == ConnectionState.done)
            for (final comment in snapshot.data ?? const <PdfCommentWaypoint>[])
              if (comment.name!.toLowerCase().contains(query))
                ListTile(
                  leading: const PhosphorIcon(PhosphorIconsLight.chatText),
                  title: Text(
                    comment.name!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    navigate(comment);
                  },
                  trailing:
                      comment.pdf.id == null ||
                          bloc.embedding?.editable == false
                      ? null
                      : IconButton(
                          tooltip: AppLocalizations.of(context).editPdfPage,
                          icon: const PhosphorIcon(PhosphorIconsLight.filePdf),
                          onPressed: () {
                            editPdfPage(
                              context,
                              bloc,
                              comment.pdf,
                              selectedKey: comment.key,
                            );
                            navigate(comment);
                          },
                        ),
                ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransformCubit, CameraTransform>(
      builder: (context, transform) {
        return BlocBuilder<DocumentBloc, DocumentState>(
          buildWhen: (previous, current) =>
              !identical(previous.page, current.page),
          builder: (context, state) => Column(
            crossAxisAlignment: .stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SearchBar(
                  controller: _searchController,
                  hintText: AppLocalizations.of(context).search,
                  leading: const PhosphorIcon(
                    PhosphorIconsLight.magnifyingGlass,
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: Material(
                  type: .transparency,
                  child: ListenableBuilder(
                    listenable: _searchController,
                    builder: (context, child) {
                      if (state is! DocumentLoadSuccess) {
                        return const SizedBox.shrink();
                      }
                      Waypoint origin = state.page.getOriginWaypoint();
                      final waypoints = state.page.waypoints
                          .where(
                            (e) =>
                                e.name != Waypoint.defaultOrigin.name &&
                                (e.name?.toLowerCase().contains(
                                      _searchController.text.toLowerCase(),
                                    ) ??
                                    true),
                          )
                          .toList();
                      // Older notes can have repeated names. Name-based events
                      // target the first match until it is renamed or removed.
                      final names = <String?>{};
                      final duplicates = {
                        for (final (index, waypoint) in waypoints.indexed)
                          if (!names.add(waypoint.name)) index,
                      };
                      return Stack(
                        children: [
                          ListView(
                            children: [
                              ContextRegion(
                                tooltip: AppLocalizations.of(context).actions,
                                builder: (context, button, controller) {
                                  return ListTile(
                                    title: Text(
                                      AppLocalizations.of(context).origin,
                                    ),
                                    selected:
                                        transform.position.toPoint() ==
                                        origin.position,
                                    onTap: () {
                                      context
                                          .read<TransformCubit>()
                                          .teleportToWaypoint(origin);
                                      context.read<DocumentBloc>().bake();
                                      widget.onNavigate?.call();
                                    },
                                    trailing: button,
                                  );
                                },
                                menuChildren: [
                                  MenuItemButton(
                                    leadingIcon: const PhosphorIcon(
                                      PhosphorIconsLight.mapPin,
                                    ),
                                    onPressed: () async {
                                      final bloc = context.read<DocumentBloc>();
                                      showDialog<void>(
                                        builder: (context) =>
                                            BlocProvider.value(
                                              value: bloc,
                                              child: WaypointCreateDialog(
                                                waypoint: origin,
                                              ),
                                            ),
                                        context: context,
                                      );
                                    },
                                    child: Text(
                                      AppLocalizations.of(context).replace,
                                    ),
                                  ),
                                  if (origin != Waypoint.defaultOrigin)
                                    MenuItemButton(
                                      leadingIcon: const PhosphorIcon(
                                        PhosphorIconsLight.clockClockwise,
                                      ),
                                      onPressed: () async {
                                        final bloc = context
                                            .read<DocumentBloc>();
                                        showDialog<void>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: Text(
                                              LeapLocalizations.of(context)
                                                  .reset,
                                            ),
                                            content: Text(
                                              AppLocalizations.of(context)
                                                  .reallyReset,
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.of(context).pop(),
                                                child: Text(
                                                  MaterialLocalizations.of(
                                                    context,
                                                  ).cancelButtonLabel,
                                                ),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  bloc.add(
                                                    WaypointChanged(
                                                      origin.name,
                                                      Waypoint.defaultOrigin,
                                                      pageName: context
                                                          .read<DocumentBloc>()
                                                          .state
                                                          .pageName,
                                                    ),
                                                  );
                                                  Navigator.of(context).pop();
                                                  final state = bloc.state;
                                                  if (state
                                                      is! DocumentLoadSuccess) {
                                                    return;
                                                  }
                                                  bloc.transformCubit
                                                      .teleportToWaypoint(
                                                        Waypoint.defaultOrigin,
                                                      );
                                                  bloc.delayedBake();
                                                },
                                                child: Text(
                                                  LeapLocalizations.of(context)
                                                      .reset,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: Text(
                                        LeapLocalizations.of(context).reset,
                                      ),
                                    ),
                                ],
                              ),
                              const Divider(),
                              ReorderableListView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                buildDefaultDragHandles: false,
                                itemCount: waypoints.length,
                                // Workaround for https://github.com/flutter/flutter/issues/187162. Remove once the issue is fixed.
                                proxyDecorator: (context, index, animation) {
                                  return AnimatedBuilder(
                                    animation: animation,
                                    builder: (context, child) {
                                      return Material(
                                        color: ColorScheme.of(context).surface
                                            .withValues(alpha: 0.8),
                                        elevation: 6,
                                        shadowColor: Colors.black45,
                                        child: child,
                                      );
                                    },
                                    child: ListTile(
                                      title: Text(waypoints[index].name ?? ''),
                                    ),
                                  );
                                },
                                onReorderItem: (oldIndex, newIndex) =>
                                    context.read<DocumentBloc>().add(
                                      WaypointReordered(
                                        waypoints[oldIndex].name,
                                        newIndex,
                                        pageName: context
                                            .read<DocumentBloc>()
                                            .state
                                            .pageName,
                                      ),
                                    ),
                                itemBuilder: (BuildContext context, int index) {
                                  final waypoint = waypoints[index];
                                  void navigate() {
                                    context
                                        .read<TransformCubit>()
                                        .teleportToWaypoint(waypoint);
                                    context.read<DocumentBloc>().bake();
                                    widget.onNavigate?.call();
                                  }

                                  if (duplicates.contains(index)) {
                                    return ListTile(
                                      key: ValueKey((waypoint.name, index)),
                                      title: Text(waypoint.name ?? ''),
                                      subtitle: Text(
                                        LeapLocalizations.of(context)
                                            .alreadyExists,
                                      ),
                                      onTap: navigate,
                                    );
                                  }
                                  return ReorderableListItem(
                                    key: ValueKey(waypoint.name ?? ''),
                                    index: index,
                                    child: EditableListTile(
                                      initialValue: waypoint.name,
                                      validator: (value) =>
                                          _validateWaypointName(
                                            context,
                                            value,
                                            oldName: waypoint.name,
                                          ),
                                      onTap: navigate,
                                      onSaved: (value) =>
                                          context.read<DocumentBloc>().add(
                                            WaypointChanged(
                                              waypoint.name,
                                              waypoint.copyWith(name: value),
                                              pageName: context
                                                  .read<DocumentBloc>()
                                                  .state
                                                  .pageName,
                                            ),
                                          ),
                                      selected:
                                          transform.position.toPoint() ==
                                          waypoint.position,
                                      actions: [
                                        MenuItemButton(
                                          leadingIcon: const PhosphorIcon(
                                            PhosphorIconsLight.mapPin,
                                          ),
                                          onPressed: () async {
                                            final bloc = context
                                                .read<DocumentBloc>();
                                            showDialog<void>(
                                              builder: (context) =>
                                                  BlocProvider.value(
                                                    value: bloc,
                                                    child: WaypointCreateDialog(
                                                      waypoint: waypoint,
                                                    ),
                                                  ),
                                              context: context,
                                            );
                                          },
                                          child: Text(
                                            AppLocalizations.of(context)
                                                .replace,
                                          ),
                                        ),
                                        MenuItemButton(
                                          leadingIcon: const PhosphorIcon(
                                            PhosphorIconsLight.trash,
                                          ),
                                          onPressed: () async {
                                            final result =
                                                await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) =>
                                                      const DeleteDialog(),
                                                );
                                            if (result != true) return;
                                            if (context.mounted) {
                                              context.read<DocumentBloc>().add(
                                                WaypointRemoved(
                                                  waypoint.name,
                                                  pageName: context
                                                      .read<DocumentBloc>()
                                                      .state
                                                      .pageName,
                                                ),
                                              );
                                            }
                                          },
                                          child: Text(
                                            AppLocalizations.of(context).delete,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              _pdfComments(state),
                              const SizedBox(height: 72),
                            ],
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: FloatingActionButton.extended(
                                backgroundColor: ColorScheme.of(context)
                                    .secondary,
                                foregroundColor: ColorScheme.of(context)
                                    .onSecondary,
                                label: Text(AppLocalizations.of(context).add),
                                icon: const PhosphorIcon(
                                  PhosphorIconsLight.plus,
                                ),
                                onPressed: () {
                                  final bloc = context.read<DocumentBloc>();
                                  showDialog<String>(
                                    builder: (context) => BlocProvider.value(
                                      value: bloc,
                                      child: const WaypointCreateDialog(),
                                    ),
                                    context: context,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class WaypointCreateDialog extends StatefulWidget {
  final Waypoint? waypoint;
  const WaypointCreateDialog({super.key, this.waypoint});

  @override
  State<WaypointCreateDialog> createState() => _WaypointCreateDialogState();
}

class _WaypointCreateDialogState extends State<WaypointCreateDialog> {
  bool _replacing = false;
  bool _saveScale = false;
  final TextEditingController _nameController = .new();
  final _nameKey = GlobalKey<FormFieldState<String>>();

  @override
  void initState() {
    super.initState();
    _replacing = widget.waypoint != null;
    _saveScale = _replacing ? widget.waypoint!.scale != null : false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _replacing
            ? AppLocalizations.of(context).replace
            : LeapLocalizations.of(context).create,
      ),
      content: Column(
        mainAxisSize: .min,
        children: [
          if (!_replacing) ...[
            TextFormField(
              key: _nameKey,
              controller: _nameController,
              validator: (name) => _validateWaypointName(context, name),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              autofocus: true,
              decoration: InputDecoration(
                filled: true,
                labelText: LeapLocalizations.of(context).name,
              ),
            ),
            const SizedBox(height: 10),
          ],
          CheckboxListTile(
            title: Text(AppLocalizations.of(context).scale),
            value: _saveScale,
            controlAffinity: .leading,
            onChanged: (value) =>
                setState(() => _saveScale = value ?? _saveScale),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        ElevatedButton(
          onPressed: () {
            final bloc = context.read<DocumentBloc>();
            final state = bloc.state;
            if (state is! DocumentLoadSuccess) return;
            if (!_replacing && !_nameKey.currentState!.validate()) return;
            final transform = bloc.transformCubit.state;
            final String? name = _replacing
                ? widget.waypoint!.name
                : _nameController.text;

            final waypoint = Waypoint(
              name,
              transform.position.toPoint(),
              _saveScale ? transform.size : null,
            );
            bloc.add(
              _replacing
                  ? WaypointChanged(name, waypoint, pageName: state.pageName)
                  : WaypointCreated(waypoint, pageName: state.pageName),
            );
            Navigator.of(context).pop();
          },
          child: Text(
            _replacing
                ? AppLocalizations.of(context).replace
                : LeapLocalizations.of(context).create,
          ),
        ),
      ],
    );
  }
}
