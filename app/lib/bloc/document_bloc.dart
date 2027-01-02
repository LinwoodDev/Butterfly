import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/helpers/page.dart';
import 'package:butterfly/helpers/point.dart';
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:replay_bloc/replay_bloc.dart';
import 'package:synchronized/synchronized.dart';

import '../cubits/settings.dart';
import '../cubits/transform.dart';
import '../embed/embedding.dart';
import '../models/defaults.dart';
import '../models/viewport.dart';
import '../renderers/renderer.dart';
import '../selections/selection.dart';
import '../services/asset.dart';
import '../services/logger.dart';
import '../services/network.dart';

part 'document_state.dart';

enum ConnectionStatus { none, server, client }

typedef ImportAssetSyncOptions = (
  NoteData data,
  List<PadElement> elements, {
  SendPort? onInvalidate,
  Map<String, String>? alreadyImported,
  Map<String, Uint8List>? assets,
});
(NoteData, List<PadElement>) _importAssetsSync(ImportAssetSyncOptions options) {
  return importAssets((
    options.$1,
    options.$2,
    onInvalidate: options.onInvalidate != null
        ? (source) => options.onInvalidate!.send(source)
        : null,
    alreadyImported: options.alreadyImported,
    assets: options.assets,
  ));
}

Future<(NoteData, List<PadElement>)> importAssetsAsync(
  NoteData data,
  List<PadElement> elements, {
  void Function(String source)? onInvalidate,
  Map<String, String>? alreadyImported,
  Map<String, Uint8List>? assets,
}) async {
  ReceivePort? port;
  StreamSubscription? subscription;
  try {
    final hasHeavyElements = elements.any(
      (e) => e is SourcedElement || e.sources.any((s) => s.startsWith('data:')),
    );
    if (kIsWeb || !hasHeavyElements) {
      return importAssets((
        data,
        elements,
        onInvalidate: onInvalidate,
        alreadyImported: alreadyImported,
        assets: assets,
      ));
    }
    if (onInvalidate != null) {
      port = ReceivePort();
      subscription = port.listen((message) {
        if (message is String) {
          onInvalidate(message);
        }
      });
    }
    return await compute(_importAssetsSync, (
      data,
      elements,
      onInvalidate: port?.sendPort,
      alreadyImported: alreadyImported,
      assets: assets,
    ));
  } finally {
    await subscription?.cancel();
    port?.close();
  }
}

List<Renderer<PadElement>> orderRenderersByPage(
  DocumentPage page,
  Iterable<Renderer<PadElement>> renderers,
) {
  final renderersById = {
    for (final renderer in renderers)
      if (renderer.element.id != null)
        (renderer.element.id, renderer.layer): renderer,
  };
  return page.layers
      .expand(
        (layer) => layer.content.map(
          (element) => renderersById[(element.id, layer.id)],
        ),
      )
      .nonNulls
      .toList();
}

Selection? _updateSelection(
  Selection? selection,
  dynamic oldElement,
  dynamic newElement,
) {
  var newSelection = selection?.remove(oldElement);
  if (newSelection != selection && selection != null) {
    if (newSelection == null) {
      newSelection = Selection.from(newElement);
    } else {
      newSelection = newSelection.insert(newElement);
    }
  }
  return newSelection;
}

String getInitialArea(DocumentPage? page) {
  return page?.areas.firstWhereOrNull((e) => e.isInitial)?.name ?? '';
}

DocumentLoadSuccess _removeUnusedAssets(
  DocumentLoadSuccess updated,
  Iterable<String> sources,
) {
  final unusedAssets = sources
      .where((source) => Uri.tryParse(source)?.scheme == '')
      .toSet();
  if (unusedAssets.isEmpty) return updated;
  unusedAssets.removeAll(updated.info.tools.expand((tool) => tool.sources));
  unusedAssets.removeAll(updated.page.sources);
  if (unusedAssets.isEmpty) return updated;

  // The edited page in the archive may be stale. Other pages can still
  // reference the same bytes, including in their backgrounds and paints.
  // Read the archive entries directly to avoid resolving and sorting the
  // entire list of page names for each page.
  for (final name in updated.data.getAssets('$kPagesArchiveDirectory/')) {
    if (name == '${updated.pageName}.json') continue;
    final bytes = updated.data.getAsset('$kPagesArchiveDirectory/$name');
    final page = bytes == null ? null : _decodePage(bytes);
    if (page == null) return updated;
    unusedAssets.removeAll(page.sources);
    if (unusedAssets.isEmpty) return updated;
  }
  for (final source in unusedAssets) {
    updated.assetService.invalidate(source);
  }
  return updated.copyWith(data: updated.data.removeAssets(unusedAssets));
}

Area _createDuplicatedArea(Area area, List<Area> existingAreas) {
  return area.copyWith(
    name: reserveUniqueName(
      existingAreas.map((e) => e.name).toSet(),
      area.name.isEmpty ? 'Area' : area.name,
    ),
  );
}

// The destination is local. Other editors receive a regular page change.
class _PageWithArea extends PageChanged {
  final String areaName;
  final Size? viewportSize;

  const _PageWithArea(super.pageName, this.areaName, [this.viewportSize]);
}

class DocumentBloc extends ReplayBloc<DocumentEvent, DocumentState> {
  final _elementEdits = Lock();
  final _historyReloadRunner = CoalescedAsyncRunner(
    delay: const Duration(milliseconds: 50),
  );
  EditorController? _editorController;
  AssetService? _assetService;

  DocumentLoadSuccess? _getPageState(String? pageName) {
    final current = state;
    if (current is! DocumentLoadSuccess) return null;
    if (pageName == null || pageName == current.pageName) return current;
    final page = current.data.getPage(pageName);
    if (page == null) return null;
    return current.copyWith(
      data: current.data.setPage(current.page, current.pageName).$1,
      page: page,
      pageName: pageName,
      invisibleLayers: {},
    );
  }

  EditorController get editorController => _editorController!;
  TransformCubit get transformCubit => editorController.transformCubit;
  NetworkingService? get networkingService =>
      _editorController?.networkingService;
  Embedding? get embedding => _editorController?.saveCubit.state.embedding;

  void showAreaProperties(String pageName, String areaName) =>
      _requestArea(_PageWithArea(pageName, areaName));

  void navigateToArea(String pageName, String areaName, Size viewportSize) =>
      _requestArea(_PageWithArea(pageName, areaName, viewportSize));

  void _requestArea(_PageWithArea request) {
    if (isClosed) return;
    if (state.pageName == request.pageName) {
      _applyAreaRequest(request, toggle: true);
    } else {
      add(request);
    }
  }

  void _applyAreaRequest(_PageWithArea request, {bool toggle = false}) {
    final current = state;
    if (isClosed ||
        current is! DocumentLoadSuccess ||
        current.pageName != request.pageName) {
      return;
    }
    final area = current.page.getAreaByName(request.areaName);
    if (area == null) return;
    final viewportSize = request.viewportSize;
    if (viewportSize == null) {
      editorController.toolCubit.changeSelection(area, toggle);
      return;
    }
    transformCubit.teleportToArea(area, viewportSize);
    add(CurrentAreaChanged(area.name, pageName: current.pageName));
  }

  DocumentInfo _renamePageReferences(
    DocumentLoadSuccess current,
    Map<String, String> renamed,
  ) {
    if (renamed.isEmpty) return current.info;
    editorController.editorSessionCubit?.renamePages(renamed);
    return _renamePresetReferences(current, renamed: renamed);
  }

  DocumentInfo _renamePresetReferences(
    DocumentLoadSuccess current, {
    Map<String, String> renamed = const {},
    AreaChanged? renamedArea,
  }) {
    final info = current.info;
    if (info.exportPresets.isEmpty) return info;
    // Older presets can use display names. Resolve these against the old
    // archive, preferring exact page IDs as in ExportSource.fromPreset.
    final pages = current.data.getPagesWithNames();
    final pageIds = {
      ...renamed,
      for (final (name, id) in pages.reversed)
        if (name.isNotEmpty) name: renamed[id] ?? id,
      for (final (_, id) in pages) id: renamed[id] ?? id,
    };
    final targetPage = pageIds[current.pageName] ?? current.pageName;
    AreaPreset update(AreaPreset entry) {
      final page = pageIds[entry.page] ?? entry.page;
      if (renamedArea == null) return entry.copyWith(page: page);
      // An embedded region has its own bounds and an independent label.
      if (entry.area == null &&
          entry.name == renamedArea.name &&
          (page.isEmpty ? state.pageName : page) == targetPage) {
        return entry.copyWith(name: renamedArea.area.name);
      }
      return entry;
    }

    return info.copyWith(
      exportPresets: [
        for (final preset in info.exportPresets)
          preset.copyWith(areas: preset.areas.map(update).toList()),
      ],
    );
  }

  factory DocumentBloc(
    ButterflyFileSystem fileSystem,
    EditorController editorController,
    WindowCubit windowCubit,
    NoteData initial,
    AssetLocation location, [
    AssetService? assetService,
    DocumentPage? page,
    String? pageName,
    bool absolute = false,
    String? currentLayer,
    String? currentCollection,
    Set<String>? invisibleLayers,
    ExternalStorage? storage,
  ]) {
    final resolvedAssetService = assetService ?? AssetService();
    editorController.saveCubit.setSaveState(
      location: location,
      storage: storage,
      absolute: absolute,
    );
    return DocumentBloc._(
      fileSystem,
      editorController,
      windowCubit,
      initial,
      resolvedAssetService,
      page,
      pageName,
      absolute,
      currentLayer,
      currentCollection,
      invisibleLayers,
    );
  }

  DocumentBloc._(
    ButterflyFileSystem fileSystem,
    EditorController editorController,
    WindowCubit windowCubit,
    NoteData initial,
    AssetService assetService, [
    DocumentPage? page,
    String? pageName,
    bool absolute = false,
    String? currentLayer,
    String? currentCollection,
    Set<String>? invisibleLayers,
  ]) : _editorController = editorController,
       _assetService = assetService,
       super(
         DocumentLoadSuccess(
           initial,
           page: page,
           assetService: assetService,
           windowCubit: windowCubit,
           absolute: absolute,
           fileSystem: fileSystem,
           pageName: pageName ?? initial.getPages(true).firstOrNull ?? '',
           currentLayer: currentLayer,
           currentCollection: currentCollection ?? '',
           invisibleLayers: invisibleLayers ?? const {},
         ),
       ) {
    _init();
  }

  DocumentBloc.error(
    ButterflyFileSystem fileSystem,
    EditorController editorController,
    WindowCubit windowCubit,
    String message, [
    StackTrace? stackTrace,
  ]) : _editorController = editorController,
       _assetService = null,
       super(
         DocumentLoadFailure(
           fileSystem: fileSystem,
           windowCubit: windowCubit,
           message: message,
           stackTrace: stackTrace,
         ),
       );

  DocumentBloc.placeholder(
    ButterflyFileSystem fileSystem,
    EditorController editorController,
    WindowCubit windowCubit,
  ) : _editorController = editorController,
      _assetService = null,
      super(
        DocumentLoadFailure(
          fileSystem: fileSystem,
          windowCubit: windowCubit,
          message: '',
        ),
      );

  void _finishPageInput(String? pageName) {
    final tools = editorController.toolCubit.state;
    tools.temporaryHandler?.onPageLeaving(this, pageName);
    tools.handler.onPageLeaving(this, pageName);
  }

  void _init() {
    Future<void> addPages(PagesAdded event, Emitter<DocumentState> emit) async {
      final current = state;
      if (current is! DocumentLoadSuccess || event.pages.isEmpty) return;
      var (data, currentId) = current.data.setPage(
        current.page,
        current.pageName,
      );
      final imported = <String, String>{};
      final importedPages = <String, String>{
        if (event.exportPresets.isNotEmpty)
          '': event.targetPage?.isNotEmpty == true
              ? event.targetPage!
              : currentId,
      };
      // Multiple insertions can renumber the same page more than once.
      final pageIds = {
        if (current.pageName != currentId) current.pageName: currentId,
        if (event.pages.any((details) => details.index != null))
          for (final id in data.getPages(true)) id: id,
      };
      late String pageName;
      late DocumentPage page;
      for (final details in event.pages) {
        page = details.resolvePage(current.page.backgrounds);
        final layers = <DocumentLayer>[];
        for (final layer in page.layers) {
          List<PadElement> elements;
          (data, elements) = await importAssetsAsync(
            data,
            layer.content,
            alreadyImported: imported,
            onInvalidate: current.assetService.invalidate,
          );
          layers.add(layer.copyWith(content: elements));
        }
        page = page.copyWith(layers: layers);
        final moved = <String, String>{};
        (data, pageName) = data.addPage(
          page,
          details.name,
          index: details.index,
          addNumber: details.addNumber,
          onPageRenamed: (oldId, newId) => moved[oldId] = newId,
        );
        if (moved.isNotEmpty) {
          pageIds.updateAll((_, id) => moved[id] ?? id);
          importedPages.updateAll((_, id) => moved[id] ?? id);
        }
        if (event.exportPresets.isNotEmpty && details.name.isNotEmpty) {
          importedPages[details.name] = pageName;
        }
      }
      pageIds.removeWhere((oldId, newId) => oldId == newId);
      final info = _renamePageReferences(
        current,
        pageIds,
      ).withImportedPresets(event.exportPresets, importedPages);
      _finishPageInput(pageIds[current.pageName] ?? currentId);
      await _saveState(
        emit,
        state: current.copyWith(
          data: data,
          info: info,
          page: page,
          pageName: pageName,
          currentAreaName: getInitialArea(page),
        ),
        reset: true,
      );
    }

    // A mixed import may have queued elements for the original page. Take
    // the document snapshot only once those edits have completed.
    on<PagesAdded>(
      (event, emit) => _elementEdits.synchronized(() => addPages(event, emit)),
    );
    Future<void> changePage(
      PageChanged event,
      Emitter<DocumentState> emit,
    ) async {
      if (emit.isDone || isClosed) return;
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (current.pageName == event.pageName) {
        if (event is _PageWithArea && !emit.isDone) {
          _applyAreaRequest(event);
        }
        final position = event.position;
        if (position != null) {
          transformCubit.teleport(position.toOffset(), event.zoom);
          await bake();
        }
        return;
      }
      final rawPage = current.data.getRawPage(event.pageName);
      if (rawPage == null) return;
      final currentRawPage = current.data.getRawPage(current.pageName);
      final useBackgroundEncode =
          (currentRawPage?.length ?? 0) >= _pageComputeThreshold ||
          current.page.content.length >= 100;
      final useBackgroundDecode = rawPage.length >= _pageComputeThreshold;
      late final Uint8List encodedPage;
      late final DocumentPage? page;
      if (useBackgroundEncode || useBackgroundDecode) {
        final results = await Future.wait<Object?>([
          useBackgroundEncode
              ? compute(_encodePage, current.page)
              : Future.value(_encodePage(current.page)),
          useBackgroundDecode
              ? compute(_decodePage, rawPage)
              : Future.value(_decodePage(rawPage)),
        ]);
        encodedPage = results[0] as Uint8List;
        page = results[1] as DocumentPage?;
      } else {
        encodedPage = _encodePage(current.page);
        page = _decodePage(rawPage);
      }
      if (page == null || emit.isDone || isClosed) return;
      // Metadata and layer edits can still arrive during isolate work.
      if (!identical(current, state)) return changePage(event, emit);
      if (event is _PageWithArea &&
          page.getAreaByName(event.areaName) == null) {
        return;
      }
      _finishPageInput(current.pageName);
      final data = current.data.setRawPage(encodedPage, current.pageName).$1;
      await _saveState(
        emit,
        state: current.copyWith(
          page: page,
          data: data,
          pageName: event.pageName,
          currentAreaName: getInitialArea(page),
        ),
        reset: true,
        documentChanged: false,
        cameraPosition: event.position,
        cameraZoom: event.zoom,
      );
      // Reload disposes the old page renderers before evicting their sources.
      // A superseded page change must not evict assets for the newer page.
      if (!emit.isDone && !isClosed) {
        if (event is _PageWithArea) _applyAreaRequest(event);
        final latest = state;
        if (latest is DocumentLoadSuccess) {
          await latest.assetService.removeUnusedSources(latest.page);
        }
      }
    }

    on<PageChanged>(
      (event, emit) =>
          _elementEdits.synchronized(() => changePage(event, emit)),
      transformer: restartable(),
    );
    on<PageReordered>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      final renamedPages = <String, String>{};
      final newData = current.data.reorderPage(event.page, event.newIndex, (
        oldName,
        newName,
      ) {
        renamedPages[oldName] = newName;
      });
      final newId = renamedPages[current.pageName];
      if (newId != null && newId != current.pageName) _finishPageInput(newId);
      _saveState(
        emit,
        state: current.copyWith(
          data: newData,
          info: _renamePageReferences(current, renamedPages),
          pageName: newId,
        ),
      );
    });
    on<PageRenamed>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      final oldId = current.data.resolvePageId(event.oldName);
      if (oldId == null) return;
      final (newData, newPageName) = current.data.renamePage(
        oldId,
        event.newName,
      );
      if (oldId == newPageName) return;
      if (current.pageName == oldId) _finishPageInput(newPageName);
      _saveState(
        emit,
        state: current.copyWith(
          data: newData,
          info: _renamePageReferences(current, {oldId: newPageName}),
          pageName: current.pageName == oldId ? newPageName : null,
        ),
      );
    });
    on<PageRemoved>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      final newData = current.data.removePage(event.page);

      String newPageName = current.pageName;
      DocumentPage? newPage = current.page;
      String? currentAreaName = current.currentAreaName;
      bool pageChanged = false;

      if (current.pageName == event.page) {
        pageChanged = true;
        _finishPageInput(null);
        final remainingPages = newData.getPages(true);
        if (remainingPages.isNotEmpty) {
          newPageName = remainingPages.first;
          newPage = newData.getPage(newPageName);
          currentAreaName = getInitialArea(newPage);
        } else {
          newPageName = '';
          newPage = DocumentPage();
          currentAreaName = '';
        }
      }

      _saveState(
        emit,
        state: current.copyWith(
          data: newData,
          pageName: newPageName,
          page: newPage,
          currentAreaName: currentAreaName,
        ),
        reset: pageChanged,
      );
      editorController.editorSessionCubit?.removePage(event.page);
    });
    on<ThumbnailCaptured>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      editorController.editorSessionCubit?.updateAutoThumbnail(false);
      final newData = current.data.setThumbnail(event.data);
      _saveState(emit, state: current.copyWith(data: newData));
    });
    Future<void> createElements(
      ElementsCreated event,
      Emitter<DocumentState> emit,
    ) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      if (!(embedding?.editable ?? true)) return;
      final assetService = current.assetService;
      final (data, elements) = await importAssetsAsync(
        current.data,
        event.elements
            .map((e) => e.copyWith(id: e.id ?? createUniqueId()))
            .toList(),
        onInvalidate: assetService.invalidate,
        assets: event.assets,
      );
      if (elements.isEmpty) return;
      final layer = event.layer ?? current.currentLayer;
      final renderers = isOffscreen
          ? <Renderer<PadElement>>[]
          : elements.map((e) => Renderer.fromInstance(e, layer)).toList();
      final presets = event.exportPresets;
      _savePageState(
        emit,
        info: presets == null
            ? null
            : current.info.withImportedPresets(presets, {'': current.pageName}),
        state: current.copyWith(
          data: data,
          page: current.page.mapLayer(
            layer,
            (e) => e.copyWith(content: [...e.content, ...elements]),
          ),
        ),
        addedElements: renderers,
        shouldRefresh: () => editorController.toolCubit
            .getHandler(
              editable:
                  editorController.saveCubit.state.embedding?.editable != false,
            )
            .onRenderersCreated(current.page, renderers),
      );
    }

    Future<void> changeElements(
      ElementsChanged event,
      Emitter<DocumentState> emit,
    ) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      if (!(embedding?.editable ?? true)) return;
      final cubit = editorController;
      final selection = cubit.toolCubit.state.selection;
      final selected = isOffscreen ? null : selection?.selected.toList();
      final page = current.page;
      final originals = {
        for (final layer in page.layers)
          for (final element in layer.content)
            if (event.elements.containsKey(element.id)) element.id!: element,
      };
      final oldRenderers = (isOffscreen
          ? <Renderer<PadElement>>[]
          : editorController.rendererCubit.renderers);
      var data = current.data;
      final imported = <String, String>{};
      final elements = <String, List<PadElement>>{};
      for (final entry in event.elements.entries) {
        final original = originals[entry.key];
        if (original == null ||
            (entry.value.length == 1 && entry.value.single == original)) {
          continue;
        }
        final sourceElements = entry.value
            .map((e) => e.copyWith(id: e.id ?? createUniqueId()))
            .toList();
        if (sourceElements.every(
          (element) => element.sources.isEmpty && element is! SourcedElement,
        )) {
          elements[entry.key] = sourceElements;
        } else {
          final (importedData, importedElements) = await importAssetsAsync(
            data,
            sourceElements,
            alreadyImported: imported,
            onInvalidate: current.assetService.invalidate,
          );
          data = importedData;
          elements[entry.key] = importedElements;
        }
      }
      if (elements.isEmpty) return;
      final replacedRenderers =
          <Renderer<PadElement>, List<Renderer<PadElement>>>{};
      for (final renderer in oldRenderers) {
        final id = renderer.element.id;
        final updated = elements[id];
        if (updated != null) {
          final updatedRenderers = <Renderer<PadElement>>[];
          for (var element in updated) {
            final newRenderer = Renderer.fromInstance(element, renderer.layer);
            updatedRenderers.add(newRenderer);
            final exists = selected?.remove(renderer);
            if (exists == true) {
              selected?.add(newRenderer);
            }
          }
          replacedRenderers[renderer] = updatedRenderers;
        }
      }
      final newPage = current.page.mapLayers(
        (layer) =>
            layer.content.any((element) => elements.containsKey(element.id))
            ? layer.copyWith(
                content: [
                  for (final element in layer.content)
                    ...elements[element.id] ?? [element],
                ],
              )
            : layer,
      );

      final updated = _removeUnusedAssets(
        current.copyWith(page: newPage, data: data),
        elements.keys.expand((id) => originals[id]!.sources),
      );

      if (!isOffscreen && selection != null) {
        cubit.toolCubit.changeSelection(
          selection.replaceSelected(selected),
          false,
        );
      }
      return _savePageState(
        emit,
        state: updated,
        rendererReplacements: replacedRenderers,
        resetAllLayers: replacedRenderers.keys.any(
          (renderer) => renderer.layer != current.currentLayer,
        ),
        shouldRefresh: () => replacedRenderers.entries
            .map(
              (element) => cubit.toolCubit
                  .getHandler(
                    editable:
                        cubit.saveCubit.state.embedding?.editable != false,
                  )
                  .onRendererUpdated(page, element.key, element.value),
            )
            .toList()
            .any((e) => e),
      );
    }

    Future<void> arrangeElements(
      ElementsArranged event,
      Emitter<DocumentState> emit,
    ) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      final temporaryRenderers = isOffscreen
          ? await createPageRenderers(current)
          : null;
      final renderers = List<Renderer<PadElement>>.from(
        temporaryRenderers ?? editorController.rendererCubit.renderers,
      );
      try {
        void insertElement(
          List<PadElement> content,
          PadElement element,
          int index,
        ) {
          if (index >= 0) {
            content.insert(index, element);
          } else {
            content.add(element);
          }
        }

        void insertRenderer(Renderer<PadElement>? renderer, int index) {
          if (renderer == null) return;
          if (index >= 0) {
            renderers.insert(index, renderer);
          } else {
            renderers.add(renderer);
          }
        }

        if (event.arrangement == .front || event.arrangement == .back) {
          final moveToFront = event.arrangement == .front;
          final newPage = current.page.mapLayers((e) {
            final content = List<PadElement>.from(e.content);
            for (final id in event.elements) {
              final index = content.indexWhere((element) => element.id == id);
              if (index == -1) continue;
              final element = content.removeAt(index);
              var newRendererIndex = renderers.indexWhere(
                (e) => e.element == element,
              );
              final renderer = newRendererIndex >= 0
                  ? renderers.removeAt(newRendererIndex)
                  : null;
              final newIndex = moveToFront ? content.length : 0;
              newRendererIndex = moveToFront ? renderers.length : 0;
              insertElement(content, element, newIndex);
              insertRenderer(renderer, newRendererIndex);
            }
            return e.copyWith(content: content);
          });
          return await _savePageState(
            emit,
            state: current.copyWith(page: newPage),
            replacedElements: renderers,
          );
        }

        final newPage = await current.page.mapLayersAsync((e) async {
          final content = List<PadElement>.from(e.content);
          for (final id in event.elements) {
            final index = content.indexWhere((element) => element.id == id);
            if (index == -1) continue;
            final element = content.removeAt(index);
            var newIndex = index;
            var newRendererIndex = renderers.indexWhere(
              (e) => e.element == element,
            );
            final renderer = newRendererIndex >= 0
                ? renderers.removeAt(newRendererIndex)
                : null;
            final rect = renderer?.rect;
            if (rect != null) {
              final hits = (await rayCastRect(
                rect,
                rotation: renderer!.rotation,
                hitElementMode: HitElementMode.touchAnywhere,
                renderers: temporaryRenderers,
                docState: current,
              )).map((e) => e.element).toList();
              final hitIndex = hits.indexOf(renderer.element);
              if (event.arrangement == .backward && hitIndex > 0) {
                newIndex = content.indexOf(hits[hitIndex - 1]);
              } else if (event.arrangement == .forward &&
                  hitIndex >= 0 &&
                  hitIndex < hits.length - 1) {
                newIndex = content.indexOf(hits[hitIndex + 1]) + 1;
              }
              if (newIndex >= 0) {
                final element = newIndex < content.length
                    ? content[newIndex]
                    : null;
                newRendererIndex = element == null
                    ? renderers.length
                    : renderers.indexWhere((e) => e.element == element);
              }
            }
            insertElement(content, element, newIndex);
            insertRenderer(renderer, newRendererIndex);
          }
          return e.copyWith(content: content);
        });
        return await _savePageState(
          emit,
          state: current.copyWith(page: newPage),
          replacedElements: renderers,
        );
      } finally {
        for (final renderer in temporaryRenderers ?? <Renderer<PadElement>>[]) {
          renderer.dispose();
        }
      }
    }

    Future<void> removeElements(
      ElementsRemoved event,
      Emitter<DocumentState> emit,
    ) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      if (!(embedding?.editable ?? true)) return;
      if (event.elements.isEmpty) return;
      final newPage = current.page.mapLayers(
        (e) => e.copyWith(
          content: e.content
              .where((element) => !event.elements.contains(element.id))
              .toList(),
        ),
      );
      if (!isOffscreen) {
        editorController.toolCubit.removeSelection(event.elements);
      }
      final removedRenderers =
          (isOffscreen
                  ? <Renderer<PadElement>>[]
                  : editorController.rendererCubit.renderers)
              .where((e) => event.elements.contains(e.element.id))
              .toList();
      for (final renderer in removedRenderers) {
        renderer.dispose();
      }
      final updated = _removeUnusedAssets(
        current.copyWith(page: newPage),
        current.page.content
            .where((element) => event.elements.contains(element.id))
            .expand((element) => element.sources),
      );
      return _savePageState(
        emit,
        state: updated,
        replacedElements:
            (isOffscreen
                    ? <Renderer<PadElement>>[]
                    : editorController.rendererCubit.renderers)
                .where((e) => !event.elements.contains(e.element.id))
                .toList(),
        resetAllLayers: removedRenderers.any(
          (renderer) => renderer.layer != current.currentLayer,
        ),
      );
    }

    on<ElementsCreated>(
      (event, emit) =>
          _elementEdits.synchronized(() => createElements(event, emit)),
    );
    // A move can immediately follow an arrangement. Finish reordering the
    // renderers before replacing any of them.
    on<ElementsArranged>(
      (event, emit) =>
          _elementEdits.synchronized(() => arrangeElements(event, emit)),
    );
    on<ElementsChanged>(
      (event, emit) =>
          _elementEdits.synchronized(() => changeElements(event, emit)),
    );
    on<ElementsRemoved>(
      (event, emit) =>
          _elementEdits.synchronized(() => removeElements(event, emit)),
    );
    on<DocumentDescriptionChanged>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _saveState(
        emit,
        state: current.copyWith(
          metadata: current.metadata.copyWith(
            name: event.name ?? current.metadata.name,
            description: event.description ?? current.metadata.description,
          ),
        ),
      );
    });
    on<ToolCreated>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _saveState(
        emit,
        state: current.copyWith(
          info: current.info.copyWith(
            tools: List.from(current.info.tools)
              ..add(event.tool.copyWith(id: event.tool.id ?? createUniqueId())),
          ),
        ),
      );
    });
    on<ToolsChanged>((event, emit) async {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      var selection = editorController.toolCubit.state.selection;
      final changedTools = event.tools
          .map((e) => e.copyWith(id: e.id ?? createUniqueId()))
          .toList();
      final changedToolsById = {
        for (final tool in changedTools)
          if (tool.id != null) tool.id!: tool,
      };
      Tool? updatedCurrent;
      Tool? updatedTemporary;
      _saveState(
        emit,
        state: current.copyWith(
          info: current.info.copyWith(
            tools: List<Tool>.from(current.info.tools).mapIndexed((
              index,
              tool,
            ) {
              var updated = tool.id == null ? null : changedToolsById[tool.id];
              if (updated == null) {
                final selectionIndex = selection?.selected.indexWhere(
                  (selected) => identical(selected, tool),
                );
                if (selectionIndex != null &&
                    selectionIndex >= 0 &&
                    selectionIndex < changedTools.length) {
                  updated = changedTools[selectionIndex];
                }
              }
              if (updated == null) {
                return tool;
              }
              selection = _updateSelection(selection, tool, updated);
              final currentTool = editorController.toolCubit.state.handler.data;
              if (currentTool is Tool &&
                  (currentTool.id != null && currentTool.id == tool.id ||
                      identical(currentTool, tool) ||
                      editorController.toolCubit.state.index == index)) {
                updatedCurrent = updated;
              }
              final tempHandler =
                  editorController.toolCubit.state.temporaryHandler;
              if (tempHandler != null &&
                  (tempHandler.data.id != null &&
                          tempHandler.data.id == tool.id ||
                      identical(tempHandler.data, tool) ||
                      editorController.toolCubit.state.temporaryIndex ==
                          index)) {
                updatedTemporary = updated;
              }
              return updated;
            }).toList(),
          ),
        ),
      );
      if (updatedCurrent != null) {
        await editorController.toolCubit.updateTool(
          editorController,
          this,
          updatedCurrent!,
        );
      }
      await editorController.toolCubit.updateTogglingTools(
        editorController,
        this,
        changedTools,
      );
      if (updatedTemporary != null) {
        await editorController.toolCubit.updateTemporaryTool(
          editorController,
          this,
          updatedTemporary!,
        );
      }
      if (selection != null) {
        editorController.toolCubit.changeSelection(selection);
      }
    });
    on<ToolsRemoved>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final tools = current.info.tools
          .where((element) => !event.tools.contains(element.id))
          .toList();
      final updated = _removeUnusedAssets(
        current.copyWith(info: current.info.copyWith(tools: tools)),
        current.info.tools
            .where((element) => event.tools.contains(element.id))
            .expand((tool) => tool.sources),
      );
      _saveState(emit, state: updated, updateIndex: true);
    });
    on<ToolsReplaced>((event, emit) async {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      await _saveState(
        emit,
        state: current.copyWith(
          info: current.info.copyWith(
            tools: event.tools
                .map((e) => e.copyWith(id: e.id ?? createUniqueId()))
                .toList(),
          ),
        ),
        updateIndex: true,
      );
    });
    on<ToolReordered>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      var tools = List<Tool>.from(current.info.tools);
      var oldIndex = tools.indexWhere((element) => element.id == event.id);
      if (oldIndex == -1) return;
      var newIndex = event.newIndex;
      if (oldIndex < 0 ||
          newIndex < 0 ||
          oldIndex >= tools.length ||
          newIndex > tools.length) {}
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = tools.removeAt(oldIndex);
      tools.insert(newIndex, item);
      final cubit = editorController;
      var nextToolIndex = cubit.toolCubit.state.index;
      if (nextToolIndex != null) {
        if (nextToolIndex == oldIndex) {
          nextToolIndex = newIndex;
        } else if (nextToolIndex > oldIndex && nextToolIndex <= newIndex) {
          nextToolIndex -= 1;
        } else if (nextToolIndex < oldIndex && nextToolIndex >= newIndex) {
          nextToolIndex += 1;
        }
        cubit.toolCubit.setIndex(nextToolIndex);
      }
      _saveState(
        emit,
        state: current.copyWith(info: current.info.copyWith(tools: tools)),
      );
    });
    on<DocumentBackgroundsChanged>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      if (!(embedding?.editable ?? true)) return;
      final List<Renderer<Background>> backgrounds = isOffscreen
          ? []
          : event.backgrounds.map(Renderer.fromInstance).toList();
      final newPage = current.page.copyWith(backgrounds: event.backgrounds);
      final updated = _removeUnusedAssets(
        current.copyWith(page: newPage),
        current.page.backgrounds.expand((background) => background.sources),
      );
      if (!isOffscreen) {
        for (final bg
            in editorController
                .rendererCubit
                .state
                .cameraViewport
                .backgrounds) {
          bg.dispose();
        }
      }
      _savePageState(emit, state: updated, backgrounds: backgrounds);
    });
    on<WaypointCreated>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      if (current.page.getWaypointByName(event.waypoint.name) != null) return;
      _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(
            waypoints: List<Waypoint>.from(current.page.waypoints)
              ..add(event.waypoint),
          ),
        ),
      );
    });
    on<WaypointChanged>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final waypoints = current.page.waypoints.toList();
      final index = waypoints.indexWhere((e) => e.name == event.name);
      if (event.name != event.waypoint.name &&
          (index < 0 ||
              current.page.getWaypointByName(event.waypoint.name) != null)) {
        return;
      }
      if (index < 0) {
        // The default origin has no entry until it is explicitly replaced.
        waypoints.add(event.waypoint);
      } else {
        waypoints[index] = event.waypoint;
      }
      _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(waypoints: waypoints),
        ),
      );
    });
    on<WaypointRemoved>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      // Older documents may contain multiple destinations with the same name.
      final index = current.page.waypoints.indexWhere(
        (e) => e.name == event.name,
      );
      if (index < 0) return;
      return _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(
            waypoints: current.page.waypoints.toList()..removeAt(index),
          ),
        ),
      );
    });
    on<WaypointReordered>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final waypoints = List<Waypoint>.from(current.page.waypoints);
      final waypoint = waypoints.firstWhereOrNull(
        (element) => element.name == event.name,
      );
      if (waypoint == null) return;
      waypoints.remove(waypoint);
      if (event.newIndex < 0 || event.newIndex > waypoints.length) return;
      waypoints.insert(event.newIndex, waypoint);
      final currentDocument = current.page.copyWith(waypoints: waypoints);
      _savePageState(emit, state: current.copyWith(page: currentDocument));
    });

    on<CollectionRenamed>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.mapLayers(
            (e) => e.copyWith(
              content: List<PadElement>.from(e.content)
                  .map(
                    (e) => e.collection == event.oldName
                        ? e.copyWith(collection: event.newName)
                        : e,
                  )
                  .toList(),
            ),
          ),
          currentCollection: current.currentCollection == event.oldName
              ? event.newName
              : current.currentCollection,
        ),
        reset: true,
        shouldRefresh: () => true,
      );
    });

    on<CollectionElementsRemoved>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.mapLayers(
            (e) => e.copyWith(
              content: List<PadElement>.from(e.content)
                  .where((e) => e.collection != event.name)
                  .toList(),
            ),
          ),
          currentCollection: current.currentCollection == event.name
              ? ''
              : current.currentCollection,
        ),
        reset: true,
      );
    });

    on<LayerOrderChanged>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      final layers = List<DocumentLayer>.from(current.page.layers);
      final layer = layers.firstWhereOrNull((e) => e.id == event.id);
      if (layer == null) return;
      layers.remove(layer);
      if (event.index < 0 || event.index > layers.length) return;
      layers.insert(event.index, layer);
      final currentDocument = current.page.copyWith(layers: layers);
      return _savePageState(
        emit,
        state: current.copyWith(page: currentDocument),
        replacedElements: orderRenderersByPage(
          currentDocument,
          (isOffscreen
              ? <Renderer<PadElement>>[]
              : editorController.rendererCubit.renderers),
        ),
        resetAllLayers: true,
      );
    }, transformer: sequential());

    on<LayerVisibilityChanged>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      final invisibleLayers = Set<String>.from(current.invisibleLayers);
      if (event.visible) {
        invisibleLayers.remove(event.id);
      } else {
        invisibleLayers.add(event.id);
      }
      final newState = current.copyWith(invisibleLayers: invisibleLayers);
      emit(newState);
      editorController.editorSessionCubit?.updateLayer(
        invisibleLayers: invisibleLayers,
      );
      editorController.rendererCubit.unbake(editorController, newState);
    });

    on<LayerCreated>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      return _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(
            layers: [
              ...current.page.layers,
              DocumentLayer(id: event.id ?? createUniqueId(), name: event.name),
            ],
          ),
        ),
      );
    }, transformer: sequential());

    on<LayerChanged>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      return _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(
            layers: current.page.layers
                .map(
                  (e) => e.id == event.id
                      ? e.copyWith(name: event.name ?? e.name)
                      : e,
                )
                .toList(),
          ),
        ),
      );
    });

    on<LayerRemoved>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final layers = current.page.layers
          .where((e) => e.id != event.id)
          .toList();
      if (layers.length == current.page.layers.length) return;
      var currentLayer = current.currentLayer;
      if (currentLayer == event.id) {
        final visible = layers.lastWhereOrNull(
          (layer) => layer.id != null && current.isLayerVisible(layer.id),
        );
        currentLayer = visible?.id ?? createUniqueId();
        if (visible == null && layers.isNotEmpty) {
          // Keep the remaining hidden content private and provide a drawing target.
          layers.add(DocumentLayer(id: currentLayer));
        }
      }
      final invisibleLayers = current.invisibleLayers.difference({event.id});
      return _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(layers: layers),
          currentLayer: currentLayer,
          invisibleLayers: invisibleLayers,
        ),
        reset: true,
      );
    }, transformer: sequential());

    on<LayersMerged>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final layers = current.page.layers;
      if (event.duplicate) {
        final ids = event.layers.toSet();
        final duplicatedIds = <String, String>{};
        final newLayers = <DocumentLayer>[];
        for (final layer in layers) {
          newLayers.add(layer);
          final id = layer.id;
          if (id == null || !ids.contains(id)) continue;
          final newId = createUniqueId();
          final content = layer.content
              .map((element) => element.copyWith(id: createUniqueId()))
              .toList();
          duplicatedIds[id] = newId;
          newLayers.add(layer.copyWith(id: newId, content: content));
        }
        if (duplicatedIds.isEmpty) return;
        final invisibleLayers = Set<String>.from(current.invisibleLayers);
        for (final entry in duplicatedIds.entries) {
          if (invisibleLayers.contains(entry.key)) {
            invisibleLayers.add(entry.value);
          }
        }
        return _savePageState(
          emit,
          state: current.copyWith(
            page: current.page.copyWith(layers: newLayers),
            currentLayer:
                duplicatedIds[current.currentLayer] ??
                duplicatedIds.values.last,
            invisibleLayers: invisibleLayers,
          ),
          reset: true,
        );
      }
      if (event.layers.length < 2) return;
      final mainLayer = event.layers.first;
      final layerIndexes = {
        for (final entry in layers.asMap().entries) entry.value.id: entry.key,
      };
      final mainLayerIndex = layerIndexes[mainLayer];
      if (mainLayerIndex == null) return;
      final mergedLayers =
          event.layers.skip(1).where(layerIndexes.containsKey).toList()
            ..sort((a, b) => layerIndexes[a]!.compareTo(layerIndexes[b]!));
      final belowLayers = mergedLayers.where(
        (element) => (layerIndexes[element] ?? -1) < mainLayerIndex,
      );
      final aboveLayers = mergedLayers.where(
        (element) => (layerIndexes[element] ?? -1) > mainLayerIndex,
      );
      var layer = current.page.getLayer(mainLayer);
      layer = layer.copyWith(
        content: [
          ...belowLayers.expand((e) => current.page.getLayer(e).content),
          ...layer.content,
          ...aboveLayers.expand((e) => current.page.getLayer(e).content),
        ],
      );
      final newLayers = layers
          .where((e) => !mergedLayers.contains(e.id))
          .map((e) => e.id == mainLayer ? layer : e)
          .toList();
      return _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.copyWith(layers: newLayers),
          currentLayer: mergedLayers.contains(current.currentLayer)
              ? mainLayer
              : current.currentLayer,
          invisibleLayers: current.invisibleLayers.difference(
            mergedLayers.toSet(),
          ),
        ),
        reset: true,
      );
    }, transformer: sequential());

    on<CurrentLayerChanged>((event, emit) async {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final newState = current.copyWith(currentLayer: event.name);
      emit(newState);
      editorController.editorSessionCubit?.updateLayer(
        currentLayer: event.name,
      );
      await editorController.rendererCubit.bake(
        editorController,
        newState,
        reset: true,
        resetAllLayers: true,
      );
    }, transformer: sequential());

    on<CurrentCollectionChanged>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      emit(current.copyWith(currentCollection: event.name));
      editorController.editorSessionCubit?.updateLayer(
        currentCollection: event.name,
      );
    });

    on<ElementsCollectionChanged>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _savePageState(
        emit,
        state: current.copyWith(
          page: current.page.mapLayers(
            (e) => e.copyWith(
              content: e.content.map((e) {
                if (event.elements.contains(e.id)) {
                  return e.copyWith(collection: event.collection);
                }
                return e;
              }).toList(),
            ),
          ),
        ),
        reset: true,
      );
    });
    on<AreasCreated>((event, emit) async {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      final areasByPage = groupBy<AreaPreset, String>(
        event.areas,
        (area) => area.page.isEmpty ? current.pageName : area.page,
      );
      var data = current.data;
      var activePage = current.page;
      var shouldRepaint = false;
      for (final entry in areasByPage.entries) {
        final pageName = entry.key;
        final page = pageName == current.pageName
            ? activePage
            : data.getPage(pageName);
        if (page == null) continue;
        final existingNames = page.areas.map((e) => e.name).toSet();
        final areas = entry.value
            .map((preset) {
              final area = preset.area;
              if (area == null) return null;
              return area.copyWith(
                name: reserveUniqueName(
                  existingNames,
                  area.name.isEmpty ? 'Area' : area.name,
                ),
              );
            })
            .nonNulls
            .toList();
        if (areas.isEmpty) continue;
        if (pageName == current.pageName) {
          for (var element in editorController.rendererCubit.renderers) {
            final needRepaint = areas.any(
              (area) => element.onAreaUpdate(data, page, area),
            );
            if (needRepaint) {
              shouldRepaint = true;
            }
          }
        }

        final hasInitial = areas.any((e) => e.isInitial);
        final existingAreas = page.areas.map((e) {
          if (hasInitial && e.isInitial) {
            return e.copyWith(isInitial: false);
          }
          return e;
        }).toList();

        final updatedPage = page.copyWith(areas: [...existingAreas, ...areas]);
        if (pageName == current.pageName) {
          activePage = updatedPage;
        } else {
          data = data.setPage(updatedPage, pageName).$1;
        }
      }
      return _saveState(
        emit,
        state: current.copyWith(data: data, page: activePage),
        shouldRefresh: () => true,
        reset: shouldRepaint,
      );
    }, transformer: sequential());
    on<AreasDuplicated>((event, emit) async {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      var data = current.data.setPage(current.page, current.pageName).$1;
      final selectedPages = event.pages
          .map(data.resolvePageId)
          .nonNulls
          .toSet();
      var currentPage = current.page;
      var currentPageChanged = false;
      for (final realPageName in selectedPages) {
        final page = data.getPage(realPageName);
        if (page == null) continue;
        final duplicatedArea = _createDuplicatedArea(event.area, page.areas);
        final areas = [
          ...page.areas.map((e) {
            if (duplicatedArea.isInitial && e.isInitial) {
              return e.copyWith(isInitial: false);
            }
            return e;
          }),
          duplicatedArea,
        ];
        final updatedPage = page.copyWith(areas: areas);
        data = data.setPage(updatedPage, realPageName).$1;
        if (realPageName == current.pageName) {
          currentPage = updatedPage;
          currentPageChanged = true;
        }
      }
      _saveState(
        emit,
        state: current.copyWith(data: data, page: currentPage),
        shouldRefresh: () => currentPageChanged,
        reset: currentPageChanged,
      );
    }, transformer: sequential());
    on<AreasRemoved>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      var data = current.data.setPage(current.page, current.pageName).$1;
      var currentPage = current.page;
      var currentAreaName = current.currentAreaName;
      var currentPageChanged = false;
      var shouldRepaint = false;
      final areasByPage = <String, Set<String>>{};
      for (final area in event.areas) {
        areasByPage.putIfAbsent(area.page, () => {}).add(area.name);
      }
      for (final entry in areasByPage.entries) {
        final page = data.getPage(entry.key);
        if (page == null) continue;
        // Legacy notes may contain duplicate names. Each requested name
        // identifies only the first matching area on its page.
        final pending = entry.value.toSet();
        final areas = List<Area>.from(page.areas)
          ..removeWhere((e) => pending.remove(e.name));
        final updatedPage = page.copyWith(areas: areas);
        data = data.setPage(updatedPage, entry.key).$1;
        if (entry.key == current.pageName) {
          currentPage = updatedPage;
          currentPageChanged = true;
          if (entry.value.contains(currentAreaName)) currentAreaName = '';
          for (var element in editorController.rendererCubit.renderers) {
            if (areas.contains(element.area) &&
                element.onAreaUpdate(current.data, currentPage, null)) {
              shouldRepaint = true;
            }
          }
        }
      }
      _saveState(
        emit,
        state: current.copyWith(
          data: data,
          page: currentPage,
          currentAreaName: currentAreaName,
        ),
        shouldRefresh: () => currentPageChanged,
        reset: shouldRepaint,
      );
    });
    on<AreaChanged>((event, emit) async {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final isOffscreen = current.pageName != state.pageName;
      if (!(embedding?.editable ?? true)) return;
      final renamed = event.name != event.area.name;
      if (renamed &&
          (event.area.name.trim().isEmpty ||
              current.page.getAreaByName(event.area.name) != null)) {
        return;
      }
      final areaIndex = current.page.areas.indexWhere(
        (e) => e.name == event.name,
      );
      if (areaIndex < 0) return;
      final oldArea = current.page.areas[areaIndex];
      final temporaryRenderers = isOffscreen && event.moveContents
          ? await createPageRenderers(current)
          : null;
      final renderers =
          temporaryRenderers ??
          (isOffscreen
              ? <Renderer<PadElement>>[]
              : editorController.rendererCubit.renderers);
      try {
        final oldSelection = isOffscreen
            ? null
            : editorController.toolCubit.state.selection;
        var selection = oldSelection;
        final hasInitial = event.area.isInitial;
        final areas = current.page.areas.mapIndexed((index, e) {
          if (index == areaIndex) {
            final updated = event.area;
            selection = _updateSelection(selection, e, updated);
            return updated;
          }
          if (hasInitial && e.isInitial) {
            final updated = e.copyWith(isInitial: false);
            selection = _updateSelection(selection, e, updated);
            return updated;
          }
          return e;
        }).toList();
        var currentDocument = current.page.copyWith(areas: areas);
        final movedElements = <String, PadElement>{};
        if (event.moveContents) {
          final delta = Offset(
            event.area.position.x - oldArea.position.x,
            event.area.position.y - oldArea.position.y,
          );
          if (delta != .zero) {
            for (final renderer in renderers) {
              final id = renderer.element.id;
              final rect = renderer.expandedRect ?? renderer.rect;
              if (id == null || rect == null || !oldArea.rect.overlaps(rect)) {
                continue;
              }
              final transformed = renderer.transform(position: delta);
              if (transformed != null) {
                movedElements[id] = transformed.element;
              }
            }
            if (movedElements.isNotEmpty) {
              currentDocument = currentDocument.mapLayers(
                (layer) => layer.copyWith(
                  content: layer.content
                      .map((element) => movedElements[element.id] ?? element)
                      .toList(),
                ),
              );
            }
          }
        }
        final shouldRepaint =
            !isOffscreen &&
            renderers.any(
              (element) =>
                  element.area?.name == event.name &&
                  element.onAreaUpdate(
                    current.data,
                    currentDocument,
                    event.area,
                  ),
            );
        if (selection != null && selection != oldSelection) {
          editorController.toolCubit.changeSelection(selection);
        }
        await _savePageState(
          emit,
          info: renamed
              ? _renamePresetReferences(current, renamedArea: event)
              : null,
          state: current.copyWith(
            page: currentDocument,
            currentAreaName: renamed && current.currentAreaName == event.name
                ? event.area.name
                : current.currentAreaName,
          ),
          reset: shouldRepaint || movedElements.isNotEmpty,
        );
      } finally {
        for (final renderer in temporaryRenderers ?? <Renderer<PadElement>>[]) {
          renderer.dispose();
        }
      }
    });
    on<AreaReordered>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final areas = List<Area>.from(current.page.areas);
      final area = areas.firstWhereOrNull(
        (element) => element.name == event.name,
      );
      if (area == null) return;
      areas.remove(area);
      if (event.newIndex < 0 || event.newIndex > areas.length) return;
      areas.insert(event.newIndex, area);
      final currentDocument = current.page.copyWith(areas: areas);
      _savePageState(emit, state: current.copyWith(page: currentDocument));
    });
    on<ExportPresetCreated>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (current.info.getExportPreset(event.name) != null) return;
      final preset = ExportPreset(name: event.name, areas: event.areas);
      var currentInfo = current.info;
      currentInfo = currentInfo.copyWith(
        exportPresets: List<ExportPreset>.from(currentInfo.exportPresets)
          ..add(preset),
      );
      _saveState(emit, state: current.copyWith(info: currentInfo));
    });
    on<ExportPresetUpdated>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      var currentInfo = current.info;
      final presets = currentInfo.exportPresets.map((e) {
        if (e.name == event.name) {
          return e.copyWith(areas: event.areas);
        }
        return e;
      }).toList();
      currentInfo = currentInfo.copyWith(exportPresets: presets);
      _saveState(emit, state: current.copyWith(info: currentInfo));
    });
    on<ExportPresetRemoved>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      var currentInfo = current.info;
      currentInfo = currentInfo.copyWith(
        exportPresets: currentInfo.exportPresets
            .where((element) => element.name != event.name)
            .toList(),
      );
      _saveState(emit, state: current.copyWith(info: currentInfo));
    });
    on<CurrentAreaChanged>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (event.pageName != null && event.pageName != current.pageName) return;
      if (!(embedding?.editable ?? true)) return;
      emit(current.copyWith(currentAreaName: event.name));
      delayedBake();
    });
    on<PackAdded>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      var name = event.pack.name ?? '';
      var i = 1;
      while (current.data.getBundledPack(name) != null) {
        name = '${event.pack.name} ($i)';
        i++;
      }
      final pack = event.pack.setName(name);
      _saveState(
        emit,
        state: current.copyWith(data: current.data.setBundledPack(pack)),
      );
    });
    on<PackUpdated>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _saveState(
        emit,
        state: current.copyWith(data: current.data.setBundledPack(event.pack)),
      );
    });
    on<PackRemoved>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      _saveState(
        emit,
        state: current.copyWith(
          data: current.data.removeBundledPack(event.name),
        ),
      );
    });
    on<AnimationAdded>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      if (current.page.getAnimation(event.animation.name) != null) return;
      final currentDocument = current.page.copyWith(
        animations: List<AnimationTrack>.from(current.page.animations)
          ..add(event.animation),
      );
      _savePageState(emit, state: current.copyWith(page: currentDocument));
    });
    on<AnimationUpdated>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final currentDocument = current.page.copyWith(
        animations: current.page.animations.map((e) {
          if (e.name == event.name) {
            return event.animation;
          }
          return e;
        }).toList(),
      );
      _savePageState(emit, state: current.copyWith(page: currentDocument));
    });
    on<AnimationRemoved>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      if (!(embedding?.editable ?? true)) return;
      final currentDocument = current.page.copyWith(
        animations: current.page.animations
            .where((element) => element.name != event.name)
            .toList(),
      );
      _savePageState(emit, state: current.copyWith(page: currentDocument));
    });
    on<PresentationModeEntered>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      final newState = DocumentPresentationState(
        this,
        current,
        event.track,
        event.fullScreen,
      );
      editorController.toolCubit.updateHandler(
        this,
        editorController.rendererCubit,
        newState.handler,
      );
      emit(newState);
    });
    on<PresentationModeExited>((event, emit) {
      final current = state;
      if (current is! DocumentPresentationState) return;
      emit(current.oldState);
      editorController.toolCubit.changeTool(editorController, this);
      setFullScreen(current.fullScreen);
    });
    on<PresentationTick>((event, emit) {
      final current = state;
      if (current is! DocumentPresentationState) return;
      emit(current.copyWith(frame: event.tick));
    });
    on<AssetUpdated>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      var data = current.data;
      if (!validAssetPaths.any((e) => event.path.startsWith('$e/'))) return;
      data = data.setAsset(event.path, Uint8List.fromList(event.data));
      current.assetService.invalidate(event.path);
      final updatedRenderers = editorController.rendererCubit.renderers
          .where(
            (e) => e.onAssetUpdate(
              data,
              current.assetService,
              current.page,
              event.path,
            ),
          )
          .toList();
      editorController.rendererCubit.invalidateRenderers(updatedRenderers);
      _saveState(
        emit,
        state: current.copyWith(data: data),
        reset: updatedRenderers.isNotEmpty,
      );
    });
    on<ElementsLayerConverted>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final elements = current.page.content
          .where((element) => event.elements.contains(element.id))
          .toList();
      final newLayer = DocumentLayer(
        id: createUniqueId(),
        name: event.name,
        content: elements,
      );
      var newPage = current.page.mapLayers(
        (e) => e.copyWith(
          content: e.content
              .where((element) => !event.elements.contains(element.id))
              .toList(),
        ),
      );
      newPage = newPage.copyWith(layers: [...newPage.layers, newLayer]);
      _savePageState(emit, state: current.copyWith(page: newPage), reset: true);
    });
    on<ElementsLayerMoved>((event, emit) {
      final current = _getPageState(event.pageName);
      if (current is! DocumentLoadSuccess) return;
      final layers = current.page.layers;
      final target = layers.singleWhereOrNull(
        (layer) => layer.id == event.layerId,
      );
      if (target == null) return;
      final ids = event.elements.toSet();
      final moved = [
        for (final layer in layers)
          if (layer.id != target.id)
            for (final element in layer.content)
              if (ids.contains(element.id)) element,
      ];
      if (moved.isEmpty) return;
      final newPage = current.page.mapLayers((layer) {
        if (layer.id == target.id) {
          return layer.copyWith(content: [...layer.content, ...moved]);
        }
        return layer.copyWith(
          content: layer.content
              .where((element) => !ids.contains(element.id))
              .toList(),
        );
      });
      _savePageState(emit, state: current.copyWith(page: newPage), reset: true);
    });
    on<EncryptionChanged>((event, emit) {
      final current = state;
      if (current is! DocumentLoadSuccess) return;
      var data = current.data;
      final password = event.password;
      data = data.changePassword(password);
      _saveState(
        emit,
        state: current.copyWith(
          data: data,
          passwordRevision: editorController.saveCubit.passwordRevision,
        ),
      );
    });
    on<DocumentRebuilt>((event, emit) {
      var state = this.state;
      if (state is! DocumentLoadSuccess) return;
      final data = NoteData.fromData(event.data);
      final pages = data.getPages(true);
      final pageName = pages.contains(state.pageName)
          ? state.pageName
          : pages.firstOrNull ?? '';
      final page = data.getPage(pageName) ?? const DocumentPage();
      final metadata = data.getMetadata();
      var info = data.getInfo() ?? state.info;
      if (networkingService?.settings.syncToolbar == false) {
        info = info.copyWith(tools: state.info.tools);
      }
      _saveState(
        emit,
        state: state.copyWith(
          page: page,
          pageName: pageName,
          data: data,
          metadata: metadata,
          info: info,
          currentAreaName:
              pageName == state.pageName &&
                  (state.currentAreaName.isEmpty ||
                      page.areas.any(
                        (area) => area.name == state.currentAreaName,
                      ))
              ? state.currentAreaName
              : getInitialArea(page),
        ),
        resetAll: true,
      );
      editorController.toolCubit.state.handler.onDocumentRestored(this);
    });
  }

  @override
  void onTransition(
    covariant Transition<ReplayEvent, DocumentState> transition,
  ) {
    if (transition.event is! DocumentEvent) {
      networkingService?.testForInits(transition.nextState);
    }
    super.onTransition(transition);
  }

  Future<void> _savePageState(
    Emitter<DocumentState> emit, {
    required DocumentLoadSuccess state,
    DocumentInfo? info,
    List<Renderer<PadElement>> addedElements = const [],
    List<Renderer<PadElement>>? replacedElements,
    Map<Renderer<PadElement>, List<Renderer<PadElement>>>? rendererReplacements,
    List<Renderer<Background>>? backgrounds,
    bool reset = false,
    bool resetAllLayers = false,
    bool Function()? shouldRefresh,
  }) {
    final current = this.state;
    if (current is! DocumentLoadSuccess) return Future.value();
    final isOffscreen = state.pageName != current.pageName;
    if (isOffscreen) {
      final data = state.data.setPage(state.page, state.pageName).$1;
      final page = data.getPage(current.pageName) ?? current.page;
      return _saveState(
        emit,
        state: current.copyWith(
          data: data,
          page: page,
          info: info,
          currentAreaName:
              current.currentAreaName.isEmpty ||
                  page.areas.any((area) => area.name == current.currentAreaName)
              ? current.currentAreaName
              : '',
        ),
        reset: page != current.page,
      );
    }
    return _saveState(
      emit,
      state: info == null ? state : state.copyWith(info: info),
      addedElements: addedElements,
      replacedElements: replacedElements,
      rendererReplacements: rendererReplacements,
      backgrounds: backgrounds,
      reset: reset,
      resetAllLayers: resetAllLayers,
      shouldRefresh: shouldRefresh,
    );
  }

  /// Creates independent renderers for a page. The caller must dispose them.
  Future<List<Renderer<PadElement>>> createPageRenderers(
    DocumentLoadSuccess current,
  ) async {
    final renderers = current.page.layers
        .expand(
          (layer) => layer.content.map(
            (element) => Renderer.fromInstance(element, layer.id),
          ),
        )
        .toList();
    try {
      await Future.wait(
        renderers.map(
          (renderer) async => await renderer.setup(
            transformCubit,
            current.data,
            current.assetService,
            current.page,
          ),
        ),
      );
      return renderers;
    } catch (_) {
      for (final renderer in renderers) {
        renderer.dispose();
      }
      rethrow;
    }
  }

  Future<void> _saveState(
    Emitter<DocumentState> emit, {
    DocumentLoadSuccess? state,
    List<Renderer<PadElement>> addedElements = const [],
    List<Renderer<PadElement>>? replacedElements,
    Map<Renderer<PadElement>, List<Renderer<PadElement>>>? rendererReplacements,
    List<Renderer<Background>>? backgrounds,
    bool reset = false,
    bool unbake = false,
    bool resetAllLayers = false,
    bool? resetAll,
    bool Function()? shouldRefresh,
    bool updateIndex = false,
    bool documentChanged = true,
    Point<double>? cameraPosition,
    double? cameraZoom,
  }) async {
    if (this.state is! DocumentLoadSuccess && state == null) return;
    if (resetAll != null) {
      reset = resetAll;
      unbake = resetAll;
    }
    final oldState = this.state is DocumentLoadSuccess
        ? this.state as DocumentLoadSuccess
        : null;
    state ??= this.state as DocumentLoadSuccess;
    final session = editorController.editorSessionCubit;
    if (oldState != null && oldState.pageName != state.pageName) {
      session?.updatePage(state.pageName);
      if (reset) {
        if (session == null) editorController.transformCubit.reset();
        state = state.copyWith(
          currentLayer: state.page.drawingLayer(
            state.invisibleLayers,
            preferred: session?.state.layers.currentLayer,
          ),
        );
      }
    }
    if (session?.state.layers.currentLayer != state.currentLayer ||
        oldState?.invisibleLayers != state.invisibleLayers) {
      session?.updateLayer(
        currentLayer: state.currentLayer,
        invisibleLayers: state.invisibleLayers,
      );
    }
    if (cameraPosition != null) {
      transformCubit.teleport(cameraPosition.toOffset(), cameraZoom);
    }
    emit(state);
    if (oldState != null && oldState.pageName != state.pageName) {
      networkingService?.onPageChanged();
    }
    return editorController.stateChanged(
      state,
      this,
      oldState: oldState,
      addedElements: addedElements,
      replacedElements: replacedElements,
      rendererReplacements: rendererReplacements,
      backgrounds: backgrounds,
      reset: reset,
      unbake: unbake,
      resetAllLayers: resetAllLayers,
      shouldRefresh: shouldRefresh,
      updateIndex: updateIndex,
      documentChanged: documentChanged,
    );
  }

  @override
  void onEvent(ReplayEvent event) {
    super.onEvent(event);

    if (event is DocumentEvent) {
      networkingService?.onEvent(event);
    }
  }

  Future<void> refresh({bool allowBake = true}) async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoadSuccess || cubit == null) return;
    return cubit.toolCubit.refresh(cubit, current, allowBake: allowBake);
  }

  /// Lightweight refresh that only updates foregrounds without rebaking.
  /// Use this when handler internal state changes but document hasn't changed.
  Future<void> refreshForegrounds() async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoadSuccess || cubit == null) return;
    return cubit.toolCubit.refreshForegrounds(cubit, current);
  }

  /// Coalesces high-frequency foreground updates to at most once per frame.
  Future<void> delayedRefreshForegrounds() async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoadSuccess || cubit == null) return;
    return cubit.toolCubit.delayedRefreshForegrounds(cubit, current);
  }

  /// Ultra-lightweight update for cursor changes only.
  void updateCursor(MouseCursor cursor) {
    _editorController?.toolCubit.setCursor(cursor);
  }

  Future<void> refreshToolbar() =>
      _editorController?.toolCubit.refreshToolbar(this) ?? Future.value();

  Future<void> bake({
    Size? viewportSize,
    double? pixelRatio,
    bool reset = false,
  }) async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoaded || cubit == null) return;
    return cubit.rendererCubit.bake(
      cubit,
      current,
      viewportSize: viewportSize,
      pixelRatio: pixelRatio,
      reset: reset,
    );
  }

  Future<void> delayedBake({
    Size? viewportSize,
    double? pixelRatio,
    bool reset = false,
    bool testTransform = false,
  }) {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoaded || cubit == null) return Future.value();
    return cubit.rendererCubit.delayedBake(
      cubit,
      current,
      viewportSize: viewportSize,
      pixelRatio: pixelRatio,
      reset: reset,
      testTransform: testTransform,
    );
  }

  void cancelDelayedBake() {
    _editorController?.rendererCubit.cancelDelayedBake();
  }

  Future<void> load() async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoaded || cubit == null) return;
    if (!cubit.saveCubit.state.location.isEmpty) {
      cubit.saveCubit.setSaveState(
        saved: SaveState.saved,
        isCreating: false,
        keepRead: true,
      );
    } else {
      cubit.saveCubit.setSaveState(isCreating: true);
    }
    await cubit.rendererCubit.loadElements(cubit, current);
    await cubit.init(this);
  }

  Future<void> reload() async {
    return _editorController?.reload(this);
  }

  Future<Uint8List?> renderCurrentViewThumbnail() async {
    final current = state;
    if (current is! DocumentLoadSuccess) return null;
    final controller = editorController;
    final viewport = controller.rendererCubit.state.cameraViewport;
    final rect = viewport.toRealRect();
    if (rect.width <= 0 || rect.height <= 0 || viewport.scale <= 0) {
      return null;
    }
    const targetAspectRatio = kThumbnailWidth / kThumbnailHeight;
    var captureWidth = rect.width;
    var captureHeight = captureWidth / targetAspectRatio;
    if (captureHeight > rect.height) {
      captureHeight = rect.height;
      captureWidth = captureHeight * targetAspectRatio;
    }
    final widthOffset = (rect.width - captureWidth) / 2;
    final heightOffset = (rect.height - captureHeight) / 2;
    final quality = kThumbnailWidth / (captureWidth * viewport.scale);
    final thumbnail = await controller.rendererCubit.render(
      controller,
      current.data,
      current.page,
      current.info,
      ImageExportOptions(
        width: captureWidth * viewport.scale,
        height: captureHeight * viewport.scale,
        quality: quality,
        scale: viewport.scale,
        x: rect.left + widthOffset,
        y: rect.top + heightOffset,
      ),
      invisibleLayers: current.invisibleLayers,
      docState: current,
    );
    return thumbnail?.buffer.asUint8List();
  }

  Future<Uint8List?> renderAutomaticThumbnail() async {
    final controller = editorController;
    final framing = controller
        .settingsCubit
        .state
        .documentStatePersistence
        .thumbnailFraming;
    if (framing == ThumbnailFraming.viewport) {
      return renderCurrentViewThumbnail();
    }
    final current = state;
    if (current is! DocumentLoadSuccess) return null;
    final contentBounds = controller.rendererCubit.renderers
        .where((renderer) => current.isLayerVisible(renderer.layer))
        .map((renderer) => renderer.expandedRect)
        .whereType<Rect>()
        .where((rect) => rect.isFinite && !rect.isEmpty)
        .expandRects();
    final bounds = contentBounds == null
        ? Rect.fromLTWH(
            0,
            0,
            kThumbnailWidth.toDouble(),
            kThumbnailHeight.toDouble(),
          )
        : contentBounds.inflate(
            max(contentBounds.width, contentBounds.height) * 0.04,
          );
    final scale = min(
      kThumbnailWidth / bounds.width,
      kThumbnailHeight / bounds.height,
    );
    final thumbnail = await controller.rendererCubit.render(
      controller,
      current.data,
      current.page,
      current.info,
      ImageExportOptions(
        width: kThumbnailWidth.toDouble(),
        height: kThumbnailHeight.toDouble(),
        scale: scale,
        x: bounds.center.dx - kThumbnailWidth / scale / 2,
        y: bounds.center.dy - kThumbnailHeight / scale / 2,
      ),
      invisibleLayers: current.invisibleLayers,
      docState: current,
    );
    return thumbnail?.buffer.asUint8List();
  }

  Future<void> captureAutomaticThumbnail() async {
    final persistence =
        editorController.settingsCubit.state.documentStatePersistence;
    if (!persistence.enabled ||
        !persistence.autoThumbnail ||
        editorController.editorSessionCubit?.state.autoThumbnail != true ||
        embedding != null ||
        editorController.saveCubit.state.saved != SaveState.saved) {
      return;
    }
    final bytes = await renderAutomaticThumbnail();
    final current = state;
    if (bytes == null ||
        current is! DocumentLoadSuccess ||
        isClosed ||
        editorController.saveCubit.state.saved != SaveState.saved ||
        listEquals(current.data.getThumbnail(), bytes)) {
      return;
    }
    emit(current.copyWith(data: current.data.setThumbnail(bytes)));
    editorController.saveCubit.setSaveState(saved: SaveState.unsaved);
    await editorController.saveCubit.save(
      this,
      editorController.networkingService,
      thumbnailOnly: true,
      editorSessionCubit: editorController.editorSessionCubit,
    );
  }

  void _scheduleHistoryReload() =>
      unawaited(_historyReloadRunner.schedule(reload));

  Future<void> createTemplate(
    String? remote, {
    String? directory,
    String? name,
    String? fileName,
  }) async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoadSuccess || cubit == null) return;
    final data = await current.saveData();
    final render = await cubit.rendererCubit.render(
      cubit,
      current.data,
      current.page,
      current.info,
      ImageExportOptions(
        width: kThumbnailWidth.toDouble(),
        height: kThumbnailHeight.toDouble(),
      ),
      docState: current,
    );
    final thumbnail = render?.buffer.asUint8List();
    final settings = current.settingsCubit.state;
    final remoteStorage = settings.getRemote(remote);
    await current.fileSystem
        .buildTemplateSystem(remoteStorage)
        .createFile(
          name ?? '',
          data.createTemplate(
            name: name,
            thumbnail: thumbnail,
            directory: directory,
            fileName: fileName,
          ),
        );
  }

  Future<void> replaceTemplate(
    TemplateFileSystem templateSystem,
    String path,
    FileMetadata metadata,
  ) async {
    final current = state;
    final cubit = _editorController;
    if (current is! DocumentLoadSuccess || cubit == null) return;
    final data = await current.saveData();
    await templateSystem.updateFile(
      path,
      data.createTemplate(
        name: metadata.name,
        description: metadata.description,
        directory: metadata.directory,
        fileName: metadata.fileName,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _historyReloadRunner.disposeAndWait();
    clearHistory();
    final currentState = state;
    final editorController = _editorController;
    final transformCubit = editorController?.transformCubit;
    final assetService = _assetService;
    if (editorController != null && !editorController.isClosed) {
      await editorController.close();
    }
    if (transformCubit != null && !transformCubit.isClosed) {
      await transformCubit.close();
    }
    await assetService?.dispose();
    _editorController = null;
    _assetService = null;
    if (currentState is DocumentLoaded && !isClosed) {
      emit(
        DocumentLoadInProgress(
          fileSystem: currentState.fileSystem,
          windowCubit: currentState.windowCubit,
        ),
      );
    }
    return super.close();
  }

  /// Returns null on failure so callers can keep the editor open for retry.
  Future<AssetLocation?> save({
    AssetLocation? location,
    String? name,
    bool force = false,
    bool isAutosave = false,
  }) async {
    final controller = _editorController;
    if (controller == null || controller.isClosed) return null;
    try {
      return await controller.saveCubit.save(
        this,
        controller.networkingService,
        location: location,
        name: name,
        force: force,
        isAutosave: isAutosave,
        editorSessionCubit: controller.editorSessionCubit,
      );
    } catch (error, stackTrace) {
      talker.error('Could not save note', error, stackTrace);
      if (!controller.isClosed) controller.onSaveFailed?.call();
      return null;
    }
  }

  bool isInBounds(Offset globalPosition) {
    final state = this.state;
    if (state is! DocumentLoadSuccess) return false;
    final area = state.currentArea;
    if (area == null) return true;
    return area.rect.contains(globalPosition);
  }

  /// Returns hits in canvas paint order, from back to front.
  Future<Set<Renderer<PadElement>>> rayCast(
    Offset globalPosition,
    double radius, {
    CameraTransform? transform,
    bool useCollection = false,
    bool useLayer = false,
    HitElementMode? hitElementMode,
  }) async {
    return rayCastRect(
      Rect.fromCircle(center: globalPosition, radius: radius),
      rotation:
          -(transform ??
                  _editorController?.transformCubit.state ??
                  const CameraTransform())
              .rotation *
          180 /
          pi,
      transform: transform,
      useCollection: useCollection,
      useLayer: useLayer,
      hitElementMode: hitElementMode,
    );
  }

  /// Cast a document-space rectangle, rotated about its center in degrees.
  Future<Set<Renderer<PadElement>>> rayCastRect(
    Rect rect, {
    double rotation = 0,
    CameraTransform? transform,
    bool useCollection = false,
    bool useLayer = false,
    HitElementMode? hitElementMode,
    List<Renderer<PadElement>>? renderers,
    DocumentLoadSuccess? docState,
  }) async {
    rect = rect.normalized();
    // Spacer queries use half-planes. Clip them to document content before
    // building a polygon so infinite corners never enter the geometry code.
    if (!rect.isFinite) {
      final bounds = _editorController?.rendererCubit.renderers
          .map((renderer) => renderer.expandedRect)
          .nonNulls
          .fold<Rect?>(
            null,
            (bounds, rect) => bounds?.expandToInclude(rect) ?? rect,
          );
      if (bounds == null) return {};
      rect = rect.intersect(bounds.inflate(1));
      if (rect.isEmpty) return {};
    }
    return rayCastPolygon(
      rect.toPolygon(rotation: rotation * pi / 180),
      transform: transform,
      useCollection: useCollection,
      useLayer: useLayer,
      hitElementMode: hitElementMode,
      renderers: renderers,
      docState: docState,
    );
  }

  Future<Set<Renderer<PadElement>>> rayCastPolygon(
    List<Offset> points, {
    CameraTransform? transform,
    bool useCollection = false,
    bool useLayer = false,
    HitElementMode? hitElementMode,
    List<Renderer<PadElement>>? renderers,
    DocumentLoadSuccess? docState,
  }) async {
    final state = docState ?? this.state;
    final cubit = _editorController;
    if (state is! DocumentLoadSuccess || cubit == null) return {};
    if (points.isEmpty ||
        points.any((point) => !point.dx.isFinite || !point.dy.isFinite)) {
      return {};
    }
    var bounds = Rect.fromPoints(points.first, points.first);
    for (final point in points.skip(1)) {
      bounds = bounds.expandToInclude(Rect.fromPoints(point, point));
    }
    final candidates =
        renderers ?? cubit.rendererCubit.visibleRenderers(bounds.inflate(1e-7));
    if (candidates.isEmpty) return {};
    transform ??= cubit.transformCubit.state;
    hitElementMode ??= HitElementMode.touchAnywhere;

    final params = _RayCastPolygonParams(
      state.invisibleLayers,
      candidates.map((e) => _SmallRenderer.fromRenderer(e)).toList(),
      points,
      transform.size,
      useCollection ? state.currentCollection : null,
      useLayer ? state.currentLayer : null,
      hitElementMode,
    );

    // Use synchronous execution for small element counts to avoid isolate overhead
    final Set<int> result;
    if (candidates.length < 100) {
      result = _executeRayCastPolygon(params);
    } else {
      result = await compute(_executeRayCastPolygon, params);
    }
    return result.map((e) => candidates[e]).toSet();
  }

  bool get canSendUndo =>
      networkingService?.state is ClientNetworkState || canUndo;

  bool get canSendRedo =>
      networkingService?.state is ClientNetworkState || canRedo;

  void sendUndo() => _afterElementEdits(() {
    if (canSendUndo && !(networkingService?.sendUndo() ?? false)) undo();
  });

  void sendRedo() => _afterElementEdits(() {
    if (canSendRedo && !(networkingService?.sendRedo() ?? false)) redo();
  });

  void _afterElementEdits(VoidCallback action) {
    // Let the bloc deliver element events submitted in the current turn.
    Timer.run(
      () => unawaited(
        _elementEdits.synchronized(() {
          if (!isClosed) action();
        }),
      ),
    );
  }

  @override
  void undo() {
    final previous = state;
    super.undo();
    _onHistoryRestored(previous);
  }

  @override
  void redo() {
    final previous = state;
    super.redo();
    _onHistoryRestored(previous);
  }

  void _onHistoryRestored(DocumentState previous) {
    final controller = _editorController;
    if (identical(previous, state) || controller == null) return;
    final restored = state;
    if (restored is DocumentLoadSuccess) {
      controller.editorSessionCubit
        ?..updatePage(restored.pageName)
        ..updateLayer(
          currentLayer: restored.currentLayer,
          currentCollection: restored.currentCollection,
          invisibleLayers: restored.invisibleLayers,
        );
    }
    controller.toolCubit.state.handler.onDocumentRestored(this);
    _scheduleHistoryReload();
    controller.markDocumentChanged(this);
  }
}

class _SmallRenderer {
  final HitCalculator hitCalc;
  final PadElement element;
  final String? layer;

  _SmallRenderer(this.hitCalc, this.element, this.layer);
  _SmallRenderer.fromRenderer(Renderer renderer)
    : this(renderer.getHitCalculator(), renderer.element, renderer.layer);
}

class _RayCastPolygonParams {
  final Set<String> invisibleLayers;
  final List<_SmallRenderer> renderers;
  final List<Offset> polygon;
  final double size;
  final String? collection, layer;
  final HitElementMode hitElementMode;

  const _RayCastPolygonParams(
    this.invisibleLayers,
    this.renderers,
    this.polygon,
    this.size,
    this.collection,
    this.layer,
    this.hitElementMode,
  );
}

Set<int> _executeRayCastPolygon(_RayCastPolygonParams params) {
  return params.renderers
      .asMap()
      .entries
      .where((e) => !params.invisibleLayers.contains(e.value.layer))
      .where(
        (e) =>
            e.value.hitCalc.hitPolygon(
              params.polygon,
              hitElementMode: params.hitElementMode,
            ) &&
            (params.collection == null ||
                e.value.element.collection == params.collection) &&
            (params.layer == null || e.value.layer == params.layer),
      )
      .map((e) => e.key)
      .toSet();
}
