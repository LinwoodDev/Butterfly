import 'dart:async';
import 'dart:io';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly/services/logger.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:synchronized/synchronized.dart';

class DocumentStateService(
  final DocumentStateFileSystem fileSystem, {
  final DocumentStatePersistenceSettings Function()? settingsProvider,
}) {
  final _lock = Lock();
  var _cleanupStarted = false;
  DateTime? _lastCleanupAt;
  Future<void>? _scheduledCleanup;

  DocumentStatePersistenceSettings get _settings =>
      settingsProvider?.call() ?? const DocumentStatePersistenceSettings();

  bool get persistCamera => _settings.enabled && _settings.camera;
  bool get persistLayers => _settings.enabled && _settings.layers;

  bool sharesStorageWith(DocumentStateService other) {
    if (fileSystem == other.fileSystem) return true;
    final a = fileSystem.remoteSystem, b = other.fileSystem.remoteSystem;
    if (a == null || b == null || a.storage.username != b.storage.username) {
      return false;
    }
    return a.storage.buildVariantUri(variant: a.config.currentPathVariant) ==
        b.storage.buildVariantUri(variant: b.config.currentPathVariant);
  }

  Future<PersistedDocumentState?> load({
    String? contentHash,
    String? pathKey,
    bool allowContentHash = true,
  }) {
    final keys = [
      ?pathKey,
      if (allowContentHash && contentHash != null)
        documentStateContentKey(contentHash),
    ];
    if (keys.isEmpty) return Future.value(null);
    return _lock.synchronized(() async {
      final settings = _settings;
      if (!settings.enabled) return null;
      await fileSystem.initialize();
      for (final key in keys) {
        try {
          final state = await _getFileOrNull(key);
          if (state != null) return _applySettings(state, settings);
        } on NetworkException catch (e, stackTrace) {
          // A renamed offline document can still have a cached content key.
          talker.warning('Failed to load document state', e, stackTrace);
        } on SyncQueueConflict catch (e, stackTrace) {
          // An inaccessible state cache must not prevent opening the note.
          talker.warning('Cannot open document state cache', e, stackTrace);
          return null;
        }
      }
      return null;
    });
  }

  Future<void> save(
    PersistedDocumentState state, {
    String? contentKey,
    String? pathKey,
    String? previousContentKey,
    String? previousPathKey,
    required bool persistentChanged,
  }) {
    final hasAnyKey =
        contentKey != null ||
        pathKey != null ||
        previousContentKey != null ||
        previousPathKey != null;

    if (!hasAnyKey) {
      return Future.value();
    }
    return _lock.synchronized(() async {
      final settings = _settings;
      if (!settings.enabled) return;
      await fileSystem.initialize();
      await _updateFile(previousPathKey, pathKey, state, persistentChanged);
      await _updateFile(
        previousContentKey,
        contentKey,
        state,
        persistentChanged,
      );
      _scheduleCleanupAfterSave(
        contentHash: state.contentHash,
        pathKey: state.pathKey,
      );
    });
  }

  Future<List<String>> _cleanupKeys() async {
    final keys = await fileSystem.getKeys();
    final remote = fileSystem.remoteSystem;
    if (remote == null) return keys;
    // Older caches can include the entire connection. Deleting a queued file
    // would also cancel its upload, including a failed upload awaiting retry.
    final pending = await remote.operationsStream.first;
    return [
      for (final path in keys.map(remote.normalizePath))
        if (isRemoteDocumentStateKey(path) &&
            !pending.any((op) => op.touches(path)))
          remote.normalizeRelativePath(path),
    ];
  }

  Future<int> cleanup({String? contentHash, String? pathKey, DateTime? now}) =>
      _lock.synchronized(() async {
        final settings = _settings;
        await fileSystem.initialize();
        final keys = await _cleanupKeys();
        final protectedKeys = <String>{};
        final deletedKeys = <String>{};
        if (contentHash != null) {
          protectedKeys.add(documentStateContentKey(contentHash));
        }
        if (pathKey != null) {
          protectedKeys.add(pathKey);
        }

        // Load all records once
        final records = <({String key, PersistedDocumentState state})>[];
        for (final key in keys) {
          final state = await _getFileOrNull(key);
          if (state == null) continue;
          records.add((key: key, state: state));
        }

        // Delete expired records
        final cutoff = (now ?? DateTime.now().toUtc()).subtract(
          Duration(days: settings.maxAgeDays),
        );
        for (final record in records) {
          final updatedAt = record.state.updatedAt;
          if (protectedKeys.contains(record.key) || updatedAt == null) continue;
          if (updatedAt.isBefore(cutoff)) {
            await fileSystem.deleteFile(record.key);
            deletedKeys.add(record.key);
          }
        }

        // Delete overflow records (oldest first)
        final remaining = records
            .where(
              (r) =>
                  !protectedKeys.contains(r.key) &&
                  !deletedKeys.contains(r.key),
            )
            .toList();
        if (remaining.length > settings.maxEntries) {
          remaining.sort((a, b) {
            final aTime =
                a.state.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final bTime =
                b.state.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return aTime.compareTo(bTime);
          });
          final overflow = remaining.length - settings.maxEntries;
          for (final record in remaining.take(overflow)) {
            await fileSystem.deleteFile(record.key);
            deletedKeys.add(record.key);
          }
        }
        return deletedKeys.length;
      });

  Future<int> cleanupAll() => _lock.synchronized(() async {
    await fileSystem.initialize();
    final keys = await _cleanupKeys();
    for (final key in keys) {
      await fileSystem.deleteFile(key);
    }
    return keys.length;
  });

  Future<void> _updateFile(
    String? oldKey,
    String? newKey,
    PersistedDocumentState state,
    bool persistentChanged,
  ) async {
    if (oldKey == null && newKey == null) return;
    if (oldKey == newKey && !persistentChanged) return;
    if (newKey == null) {
      await fileSystem.deleteFile(oldKey!);
      return;
    }

    final settings = _settings;
    var nextState = state;
    var createOnly = false;
    if (!settings.page ||
        !settings.camera ||
        !settings.locks ||
        !settings.tool ||
        !settings.navigator ||
        !settings.layers ||
        !settings.areas ||
        !settings.autoThumbnail) {
      PersistedDocumentState? existing;
      try {
        if (oldKey != null && oldKey != newKey) {
          existing = await _getFileOrNull(oldKey);
        }
        existing = await _getFileOrNull(newKey) ?? existing;
      } on NetworkException catch (error) {
        if (fileSystem.remoteSystem == null || !error.isRecoverable) rethrow;
        // An offline cache miss says nothing about the values on the server.
        createOnly = true;
        if (existing == null) oldKey = null;
      }
      nextState = _mergeDisabledSettings(state, settings, existing);
    }
    await fileSystem.updateFile(newKey, nextState, createOnly: createOnly);
    if (oldKey != null && oldKey != newKey) {
      await fileSystem.deleteFile(oldKey);
    }
  }

  PersistedDocumentState _mergeDisabledSettings(
    PersistedDocumentState state,
    DocumentStatePersistenceSettings settings,
    PersistedDocumentState? existing,
  ) {
    existing ??= const PersistedDocumentState();
    return state.copyWith(
      pageName: settings.page ? state.pageName : existing.pageName,
      camera: settings.camera ? state.camera : existing.camera,
      pageCameras: settings.camera ? state.pageCameras : existing.pageCameras,
      locks: settings.locks ? state.locks : existing.locks,
      selectedTool: settings.tool ? state.selectedTool : existing.selectedTool,
      navigator: settings.navigator ? state.navigator : existing.navigator,
      layers: settings.layers ? state.layers : existing.layers,
      areaNavigator: settings.areas
          ? state.areaNavigator
          : existing.areaNavigator,
      autoThumbnail: settings.autoThumbnail
          ? state.autoThumbnail
          : existing.autoThumbnail,
    );
  }

  PersistedDocumentState _applySettings(
    PersistedDocumentState state,
    DocumentStatePersistenceSettings settings,
  ) => state.copyWith(
    pageName: settings.page ? state.pageName : null,
    camera: settings.camera ? state.camera : const PersistedCameraState(),
    pageCameras: settings.camera
        ? {
            if (state.pageName != null) state.pageName!: state.camera,
            ...state.pageCameras,
          }
        : const {},
    locks: settings.locks ? state.locks : settings.defaultLocks,
    selectedTool: settings.tool
        ? state.selectedTool
        : const PersistedToolSelection(),
    navigator: settings.navigator
        ? state.navigator
        : const PersistedNavigatorState(),
    layers: settings.layers ? state.layers : const PersistedLayerState(),
    areaNavigator: settings.areas
        ? state.areaNavigator
        : const PersistedAreaNavigatorState(),
    autoThumbnail: settings.autoThumbnail && state.autoThumbnail,
  );

  Future<PersistedDocumentState?> _getFileOrNull(String key) async {
    try {
      return await fileSystem.getFile(key);
    } on FormatException catch (e, stackTrace) {
      talker.warning('Failed to parse document state at $key', e, stackTrace);
      return null;
    } on FileSystemException catch (e, stackTrace) {
      // The editor state is optional and may be missing or malformed on a
      // remote store even when the document itself is available.
      talker.warning('Failed to read document state at $key', e, stackTrace);
      return null;
    }
  }

  static const _minCleanupInterval = Duration(hours: 1);

  void _scheduleCleanupAfterSave({String? contentHash, String? pathKey}) {
    // Scanning every remote state record after a save is expensive and may
    // delete state still used by another connected device.
    if (fileSystem.remoteSystem != null) return;

    // Skip if cleanup already scheduled or running
    if (_scheduledCleanup != null || _cleanupStarted) return;

    // Skip if cleanup ran recently
    final last = _lastCleanupAt;
    if (last != null &&
        DateTime.now().toUtc().difference(last) < _minCleanupInterval) {
      return;
    }

    _scheduledCleanup =
        Future<void>.microtask(() {
          return _cleanupAfterSave(contentHash: contentHash, pathKey: pathKey);
        }).whenComplete(() {
          _scheduledCleanup = null;
        });
  }

  Future<void> _cleanupAfterSave({String? contentHash, String? pathKey}) async {
    if (_cleanupStarted) return;
    _cleanupStarted = true;
    try {
      await cleanup(contentHash: contentHash, pathKey: pathKey);
      _lastCleanupAt = DateTime.now().toUtc();
    } finally {
      _cleanupStarted = false;
    }
  }
}
