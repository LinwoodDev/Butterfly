import 'dart:async';

import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/helpers/page.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/views/navigator/view.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditorSessionCubit({
  required var DocumentStateService _service,
  required final TransformCubit _transformCubit,
  required PersistedDocumentState initialState,
  String? pathKey,
  String? contentHash,
}) extends Cubit<PersistedDocumentState> {
  this
    : super(
        initialState.copyWith(
          pathKey: pathKey ?? initialState.pathKey,
          contentHash: contentHash ?? initialState.contentHash,
        ),
      ) {
    _transformSubscription = _transformCubit.stream.listen(_onTransformChanged);
  }
  StreamSubscription<CameraTransform>? _transformSubscription;
  Timer? _saveDebounce;
  Future<void>? _saveFuture;
  ({
    PersistedDocumentState state,
    bool persistentChanged,
    PersistedDocumentState? previousState,
    DocumentStateService previousService,
  })?
  _pendingSave;
  var _dirty = false;

  bool get isDirty => _dirty || _pendingSave != null || _saveDebounce != null;

  static PersistedDocumentState buildInitial({
    PersistedDocumentState? restored,
    required NoteData document,
    required DocumentPage page,
    required String? fallbackPageName,
    required PersistentLockState fallbackLocks,
    String? pathKey,
    String? contentHash,
    bool isCreating = false,
  }) {
    final pages = document.getPages(true).toSet();
    final pageName =
        restored?.pageName != null && pages.contains(restored!.pageName)
        ? restored.pageName
        : fallbackPageName;
    // Visibility belongs to the whole document, including pages that have
    // not been decoded yet. Only the drawing target is local to this page.
    final layers = restored?.layers ?? const PersistedLayerState();
    final currentLayer = page.drawingLayer(
      layers.invisibleLayers,
      preferred:
          layers.pageLayers[pageName] ??
          (restored?.pageName == pageName ? layers.currentLayer : null),
    );
    return (restored ?? PersistedDocumentState(locks: fallbackLocks)).copyWith(
      pathKey: pathKey,
      contentHash: contentHash,
      pageName: pageName,
      camera:
          restored?.pageCameras[pageName] ??
          (restored?.pageName == pageName ? restored?.camera : null) ??
          const PersistedCameraState(),
      pageCameras: {
        if (restored?.pageName != null && pages.contains(restored!.pageName))
          restored.pageName!: restored.camera,
        ...Map.fromEntries(
          restored?.pageCameras.entries.where(
                (entry) => pages.contains(entry.key),
              ) ??
              const <MapEntry<String, PersistedCameraState>>[],
        ),
      },
      layers: layers.copyWith(
        currentLayer: currentLayer,
        pageLayers: {
          for (final entry in layers.pageLayers.entries)
            if (pages.contains(entry.key)) entry.key: entry.value,
          ?pageName: currentLayer,
        },
      ),
      updatedAt: restored?.updatedAt,
      autoThumbnail: restored?.autoThumbnail ?? isCreating,
    );
  }

  void updateAutoThumbnail(bool enabled) {
    if (state.autoThumbnail == enabled) return;
    emit(state.copyWith(autoThumbnail: enabled));
    _dirty = true;
    scheduleSave();
  }

  CameraTransform get cameraTransform => CameraTransform(
    _transformCubit.state.pixelRatio,
    Offset(state.camera.positionX, state.camera.positionY),
    state.camera.zoom,
    state.camera.rotation,
  );

  int resolveToolIndex(DocumentInfo info) {
    final toolId = state.selectedTool.toolId;
    if (toolId != null) {
      final index = info.tools.indexWhere((tool) => tool.id == toolId);
      if (index >= 0) return index;
    }
    final index = state.selectedTool.toolIndex;
    if (index != null && index >= 0 && index < info.tools.length) {
      return index;
    }
    return 0;
  }

  NavigatorPage get navigatorPage =>
      NavigatorPage.values.firstWhereOrNull(
        (e) => e.name == state.navigator.page,
      ) ??
      NavigatorPage.waypoints;

  void _onTransformChanged(CameraTransform transform) {
    // Ignore events queued before the current camera was restored.
    if (transform != _transformCubit.state) return;
    final camera = PersistedCameraState(
      positionX: transform.position.dx,
      positionY: transform.position.dy,
      zoom: transform.size,
      rotation: transform.rotation,
    );
    if (state.camera == camera) return;
    emit(
      state.copyWith(
        camera: camera,
        pageCameras: {
          ...state.pageCameras,
          if (state.pageName != null) state.pageName!: camera,
        },
      ),
    );
    _dirty = true;
  }

  PersistedCameraState cameraForPage(String pageName) => _service.persistCamera
      ? state.pageCameras[pageName] ?? const PersistedCameraState()
      : const PersistedCameraState();

  void updatePage(String pageName) {
    if (state.pageName == pageName) return;
    _onTransformChanged(_transformCubit.state);
    final camera = cameraForPage(pageName);
    final layers = state.layers;
    emit(
      state.copyWith(
        pageName: pageName,
        layers: layers.copyWith(
          currentLayer: _service.persistLayers
              ? layers.pageLayers[pageName] ?? ''
              : '',
        ),
        camera: camera,
        pageCameras: {
          ...state.pageCameras,
          if (state.pageName != null) state.pageName!: state.camera,
        },
      ),
    );
    _transformCubit.teleport(
      Offset(camera.positionX, camera.positionY),
      camera.zoom,
      camera.rotation,
    );
    _dirty = true;
  }

  void renamePages(Map<String, String> names) {
    _onTransformChanged(_transformCubit.state);
    Map<String, T> rename<T>(Map<String, T> values) => {
      for (final entry in values.entries)
        names[entry.key] ?? entry.key: entry.value,
    };
    emit(
      state.copyWith(
        pageName: names[state.pageName] ?? state.pageName,
        pageCameras: rename(state.pageCameras),
        layers: state.layers.copyWith(
          pageLayers: rename(state.layers.pageLayers),
        ),
      ),
    );
    _dirty = true;
  }

  void removePage(String pageName) {
    emit(
      state.copyWith(
        pageCameras: {...state.pageCameras}..remove(pageName),
        layers: state.layers.copyWith(
          pageLayers: {...state.layers.pageLayers}..remove(pageName),
        ),
      ),
    );
    _dirty = true;
  }

  void updateLocks(PersistentLockState locks) {
    if (state.locks == locks) return;
    emit(state.copyWith(locks: locks));
    _dirty = true;
  }

  void updateSelectedTool(Tool? tool, int? index) {
    final selection = PersistedToolSelection(
      toolId: tool?.id,
      toolIndex: index,
    );
    if (state.selectedTool == selection) return;
    emit(state.copyWith(selectedTool: selection));
    _dirty = true;
  }

  void updateNavigator({bool? enabled, NavigatorPage? page}) {
    final next = state.copyWith(
      navigator: state.navigator.copyWith(
        enabled: enabled ?? state.navigator.enabled,
        page: page?.name ?? state.navigator.page,
      ),
    );
    if (next == state) return;
    emit(next);
    _dirty = true;
  }

  void updateLayer({
    String? currentLayer,
    String? currentCollection,
    Set<String>? invisibleLayers,
  }) {
    final next = state.copyWith(
      layers: state.layers.copyWith(
        currentLayer: currentLayer ?? state.layers.currentLayer,
        pageLayers: currentLayer != null && state.pageName != null
            ? {...state.layers.pageLayers, state.pageName!: currentLayer}
            : state.layers.pageLayers,
        currentCollection: currentCollection ?? state.layers.currentCollection,
        invisibleLayers: invisibleLayers ?? state.layers.invisibleLayers,
      ),
    );
    if (next == state) return;
    emit(next);
    _dirty = true;
  }

  void updateAreaNavigator({bool? create, bool? exact, bool? ask}) {
    final next = state.copyWith(
      areaNavigator: state.areaNavigator.copyWith(
        create: create ?? state.areaNavigator.create,
        exact: exact ?? state.areaNavigator.exact,
        ask: ask ?? state.areaNavigator.ask,
      ),
    );
    if (next == state) return;
    emit(next);
    _dirty = true;
  }

  void scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(saveNow());
    });
  }

  void changeLocation({
    String? pathKey,
    String? contentHash,
    DocumentStateService? destination,
    bool duplicate = false,
  }) {
    final next = state.copyWith(
      pathKey: pathKey,
      contentHash: contentHash ?? state.contentHash,
    );
    _pendingSave = (
      state: next,
      previousState: duplicate ? null : state,
      previousService: _service,
      persistentChanged: true,
    );
    _service = destination ?? _service;
    _dirty = true;
    emit(next);
  }

  Future<void> saveNow({String? pathKey, String? contentHash}) async {
    _onTransformChanged(_transformCubit.state);
    final persistentChanged = _dirty;
    _saveDebounce?.cancel();
    _saveDebounce = null;
    final pathChanged = pathKey != null && pathKey != state.pathKey;
    final contentChanged =
        contentHash != null && contentHash != state.contentHash;
    if (!pathChanged && !contentChanged && !persistentChanged) {
      await _saveFuture;
      return;
    }

    final next = state.copyWith(
      pathKey: pathKey ?? state.pathKey,
      contentHash: contentHash ?? state.contentHash,
      updatedAt: DateTime.now().toUtc(),
    );
    final pending = _pendingSave;
    final previousState = pending == null ? state : pending.previousState;
    _dirty = false;
    emit(next);
    _pendingSave = (
      state: next,
      previousState: previousState,
      previousService: pending?.previousService ?? _service,
      persistentChanged:
          persistentChanged || (_pendingSave?.persistentChanged ?? false),
    );
    _saveFuture ??= _drainSaves();
    await _saveFuture;
  }

  Future<void> _drainSaves() async {
    try {
      while (_pendingSave != null) {
        final pending = _pendingSave!;
        final next = pending.state;
        final destination = _service;
        final moved = !destination.fileSystem.sharesStorageWith(
          pending.previousService.fileSystem,
        );
        final previous = pending.previousState;
        final previousHash = previous?.contentHash;
        final previousKey = previousHash == null
            ? null
            : documentStateContentKey(previousHash);
        _pendingSave = null;

        try {
          await destination.save(
            next,
            contentKey: next.contentHash == null
                ? null
                : documentStateContentKey(next.contentHash!),
            pathKey: next.pathKey,
            previousContentKey: moved ? null : previousKey,
            previousPathKey: moved ? null : previous?.pathKey,
            persistentChanged: pending.persistentChanged,
          );
          // Old keys belong to the source even when both servers use the
          // same relative path. A copy has no source records to remove.
          if (moved && previous != null) {
            await pending.previousService.save(
              previous,
              previousContentKey: previousKey,
              previousPathKey: previous.pathKey,
              persistentChanged: true,
            );
          }
        } catch (e, stackTrace) {
          // Retain the original keys for a retry, even if another edit or
          // rename arrived during the failed write. saveNow uses the latest state.
          if (_service == destination) _pendingSave = pending;
          _dirty = true;
          debugPrintStack(
            label: 'Error saving document state',
            stackTrace: stackTrace,
          );
          rethrow;
        }
      }
    } finally {
      _saveFuture = null;
    }
  }

  @override
  Future<void> close() async {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    if (_dirty || _pendingSave != null) {
      await saveNow();
    } else {
      await _saveFuture;
    }
    await _transformSubscription?.cancel();
    return super.close();
  }
}
