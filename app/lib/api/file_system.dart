import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:butterfly/api/save.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idb_shim/idb.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';

import 'connection_encryption.dart';

export 'connection_encryption.dart';

Uint8List encodeNoteData(NoteData data) =>
    Uint8List.fromList(data.exportAsBytes());
NoteData decodeNoteData(Uint8List data) => .fromData(data);

Uint8List encodeNoteFile(NoteFile file) => file.data;
NoteFile decodeNoteFile(Uint8List data) => NoteFile(data);

const butterflySubDirectory = '/Linwood/Butterfly';

String? overrideButterflyDirectory;

Future<String> getButterflyDirectory({bool usePrefs = true}) async {
  var directory = overrideButterflyDirectory;
  if (directory != null) return directory;
  String? path;
  if (usePrefs) {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('document_path')) {
      path = prefs.getString('document_path');
    }
  }
  if (path == '') {
    path = null;
  }
  if (path != null) {
    return path;
  }
  if (Platform.isAndroid) {
    path = (await getExternalStorageDirectory())?.path;
  }
  path ??= (await getApplicationDocumentsDirectory()).path;
  path = path.replaceAll('\\', '/');
  path += butterflySubDirectory;
  return path;
}

Future<String> Function(ExternalStorage? storage) _getRemoteDirectory(
  String subDirectory,
) => (storage) async {
  var path = await getButterflyDirectory(
    usePrefs:
        kIsWeb ||
        (!Platform.isAndroid && !Platform.isIOS) ||
        storage is! RemoteStorage,
  );
  if (storage != null) {
    path += '/Remotes/${storage.encodeIdentifier()}';
  }
  path += '/$subDirectory';
  return path;
};

Future<String> getButterflyDocumentsDirectory([ExternalStorage? storage]) =>
    _getRemoteDirectory('Documents')(storage);
typedef DocumentFileSystem = TypedDirectoryFileSystem<NoteFile>;
typedef TemplateFileSystem = TypedKeyFileSystem<NoteData>;
typedef PackFileSystem = TypedKeyFileSystem<NoteData>;
typedef DocumentStateFileSystem = TypedKeyFileSystem<PersistedDocumentState>;

const _documentStatesDirectory = 'DocumentStates';
final _contentKey = RegExp(r'^/content/[0-9a-f]{64}$');

bool isRemoteDocumentStateKey(String path) {
  const prefix = '/path/';
  if (!path.startsWith(prefix)) return _contentKey.hasMatch(path);
  final key = path.substring(prefix.length);
  try {
    // Older clients also encoded the connection name before the document path.
    final bytes = base64Url.decode(key);
    return base64Url.encode(bytes) == key && utf8.decode(bytes).contains(':/');
  } on FormatException {
    return false;
  }
}

bool _isStateChange(SyncOperation op) =>
    op.destination == null &&
    switch (op.type) {
      .update || .delete => isRemoteDocumentStateKey(op.path),
      .createDir => op.path == '/path' || op.path == '/content',
      .move => false,
    };

const kCorePackFileName = 'Core.bfly';

PackAssetLocation normalizeToolPresetLocation(PackAssetLocation location) =>
    location.namespace == kCorePackFileName
    ? PackAssetLocation(
        location.namespace,
        DocumentDefaults.normalizeToolPresetKey(location.key),
      )
    : location;

String getPackDisplayName(NoteData? pack, String fileName) {
  final displayName = pack?.name ?? pack?.getMetadata()?.name;
  if (displayName?.trim().isNotEmpty ?? false) return displayName!.trim();
  final normalized = fileName.split('/').last;
  return normalized.endsWith('.bfly')
      ? normalized.substring(0, normalized.length - '.bfly'.length)
      : normalized;
}

String? documentConnectionKey(ExternalStorage? storage) => switch (storage) {
  RemoteStorage() =>
    '${storage.connectionKey}:${storage.paths['documents'] ?? ''}',
  LocalStorage() => storage.getFullPath('documents'),
  null => null,
};

final passwordStorage = SecureStoragePasswordStorage();

Future<void> loadConnectionPasswords(Iterable<ExternalStorage> connections) =>
    Future.wait([
      for (final storage in connections.whereType<RemoteStorage>())
        passwordStorage.migrate(storage),
      connectionEncryptionPasswordStorage.preload(connections),
    ]);

Future<NoteData?> loadFileSystemNoteData(
  DocumentFileSystem documentSystem,
  FileSystemFile<NoteFile> file,
) async {
  try {
    final asset = await documentSystem.getAsset(file.location.path);
    if (asset is FileSystemFile<NoteFile>) {
      final data = asset.data == null
          ? null
          : loadConnectionNoteFile(documentSystem.storage, asset.data!);
      if (data?.isValid ?? false) return data;
    }
  } catch (_) {}
  final data = file.data == null
      ? null
      : loadConnectionNoteFile(documentSystem.storage, file.data!);
  return data?.isValid ?? false ? data : null;
}

Future<void> renameTemplate(
  TemplateFileSystem system,
  SettingsCubit settings,
  FavoriteLocation location,
  String name,
) async {
  name = name.trim();
  if (name.isEmpty) return;
  final source = location.path;
  // Use the latest template, not the snapshot displayed by the dialog.
  final original = await system.fileSystem.getFile(source);
  if (original == null) throw StateError('Missing template: $source');
  final template = system.onDecode(original);
  final metadata = template.getMetadata();
  if (metadata == null) throw FormatException('Invalid template: $source');
  if (metadata.name == name) return;
  final updated = template.setMetadata(metadata.copyWith(name: name));
  final target = system.convertNameToFileSystem(
    directory: location.toLocation().parent,
    name: name,
    suffix: '.bfly',
  );
  final remote = system.remoteSystem;
  final String created;
  if (remote == null) {
    created = await system.createFile(target, updated);
  } else {
    // A queued upload alone is not enough to safely remove the old key.
    created = await system.findAvailableKey(system.normalizePath(target));
    final data = system.onCreate?.call(updated) ?? updated;
    await remote.updateFile(
      created + system.config.keySuffix,
      system.onEncode(data),
      forceSync: true,
      createOnly: true,
    );
  }
  if (!listEquals(original, await system.fileSystem.getFile(source))) {
    throw StateError('Template changed during rename: $source');
  }
  await system.deleteFile(source);
  await settings.moveTemplateReferences(
    location,
    system.normalizeRelativePath(created),
  );
}

class ButterflyFileSystem {
  // ignore: unused_field
  final BuildContext _context;
  final SettingsCubit settingsCubit;
  final FileSystemConfig _documentConfig,
      _templateConfig,
      _packConfig,
      _documentStateConfig,
      _backupConfig;

  final _documentCache = <ExternalStorage?, DocumentFileSystem>{};
  final _templateCache = <ExternalStorage?, TemplateFileSystem>{};
  final _packEditLocks = Expando<Lock>();
  final _packCache = <ExternalStorage?, PackFileSystem>{};
  final _toolPresetCache =
      <PackFileSystem, Map<PackAssetLocation, FutureOr<Tool?>>>{};
  final _toolPresetPackNames = <PackFileSystem, Map<String, String>>{};
  final _documentStateCache = <ExternalStorage?, DocumentStateFileSystem>{};
  final _backupCache = <ExternalStorage?, DirectoryFileSystem>{};
  StreamSubscription<ButterflySettings>? _settingsSubscription;
  final _documentClosed = StreamController<void>.broadcast();

  Stream<void> get onDocumentClosed => _documentClosed.stream;

  void notifyDocumentClosed() {
    if (!_documentClosed.isClosed) _documentClosed.add(null);
  }

  ButterflyFileSystem(this._context, this.settingsCubit)
    : _documentConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'documents',
        variant: 'documents',
        getDirectory: getButterflyDocumentsDirectory,
        scopeRemoteCache: true,
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
        getUnnamed: () {
          final pattern = settingsCubit.state.defaultFileName.trim();
          try {
            final resolved = resolveTemplateFileName(
              pattern.isEmpty ? kDefaultFileName : pattern,
              DateTime.now(),
            );
            return resolved.isEmpty ? FileSystemConfig.unnamedDate() : resolved;
          } on FormatException {
            return FileSystemConfig.unnamedDate();
          }
        },
      ),
      _templateConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'templates',
        variant: 'templates',
        getDirectory: _getRemoteDirectory('Templates'),
        scopeRemoteCache: true,
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
        defaultStorageKey: 'defaultTemplate',
      ),
      _packConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'packs',
        variant: 'packs',
        getDirectory: _getRemoteDirectory('Packs'),
        scopeRemoteCache: true,
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
        defaultStorageKey: 'defaultPack',
      ),
      _documentStateConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'documentstates',
        variant: 'documentstates',
        getDirectory: _getRemoteDirectory(_documentStatesDirectory),
        scopeRemoteCache: true,
        migrateFromRemoteRoot: (
          directory: _documentStatesDirectory,
          accepts: _isStateChange,
        ),
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
      ),
      _backupConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'backups',
        variant: 'backups',
        getDirectory: _getRemoteDirectory('Backups'),
        scopeRemoteCache: true,
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
      ) {
    _listenSettings();
  }

  void _listenSettings() {
    var previousState = settingsCubit.state;
    _settingsSubscription = settingsCubit.stream.listen((state) {
      if (state == previousState) return;
      final previousRemotes = previousState.connections.toSet();
      final currentRemotes = state.connections.toSet();
      final removedRemotes = previousRemotes.difference(currentRemotes);
      for (final remote in removedRemotes) {
        removeCachedFileSystem(remote);
      }
      if (previousState.documentPath != state.documentPath) {
        removeCachedFileSystem(null);
      }
      if (previousState.inputConfiguration != state.inputConfiguration ||
          previousState.defaultRemote != state.defaultRemote ||
          previousState.connections != state.connections) {
        invalidateToolPresets();
      }
      previousState = state;
    });
  }

  void dispose() {
    _documentClosed.close();
    _settingsSubscription?.cancel();
    _settingsSubscription = null;
    _documentCache.clear();
    _templateCache.clear();
    _packCache.clear();
    invalidateToolPresets();
    _documentStateCache.clear();
    _backupCache.clear();
  }

  factory ButterflyFileSystem.build(BuildContext context) =>
      ButterflyFileSystem(context, context.read<SettingsCubit>());

  static const _database = 'butterfly.db';
  static const _databaseVersion = 5;
  static Future<void> _upgradeDatabase(VersionChangeEvent event) async {
    final db = event.database;
    if (event.oldVersion < 1) {
      db.createObjectStore('documents');
    }
    if (event.oldVersion < 3) {
      db.createObjectStore('templates');
    }
    if (event.oldVersion < 4) {
      db.createObjectStore('packs');
      db.createObjectStore('documents-data');
    }
    if (event.oldVersion < 5) {
      db.createObjectStore('documentstates');
      db.createObjectStore('documentstates-data');
    }
    if (event.oldVersion < 2) {
      final txn = event.transaction;
      final store = txn.objectStore('documents');
      final cursor = store.openCursor();

      await Future.wait(
        await cursor.map<Future<dynamic>>((cursor) async {
          final doc = cursor.value as Map<dynamic, dynamic>;
          doc['type'] = 'document';
          await store.put(doc);
        }).toList(),
      );
    }

    if (event.oldVersion < 4) {
      final txn = event.transaction;
      var store = txn.objectStore('templates');
      var cursor = store.openCursor();
      await Future.wait(
        await cursor.map<Future<dynamic>>((cursor) async {
          final value = cursor.value;
          if (value is! Map) return value;
          var type = value['type'];
          if (type != 'document') return value;
          final data = utf8.encode(jsonEncode(value));
          return {'type': 'document', 'data': data};
        }).toList(),
      );
      var documentStore = txn.objectStore('documents');
      await Future.wait(
        await documentStore.openCursor().map<Future<dynamic>>((cursor) async {
          var doc = cursor.value as Map<dynamic, dynamic>;
          var data = doc['data'];
          if (data is! String) return;
          var path = cursor.key as String;
          var dataStore = txn.objectStore('documents-data');
          await dataStore.put(data, path);
          doc['data'] = null;
          await documentStore.put(doc, path);
        }).toList(),
      );
      await txn.completed;
    }
  }

  TypedDirectoryFileSystem<NoteFile> buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    if (storage?.paths[_documentConfig.currentPathVariant] == '') {
      return DocumentFileSystem.disabled(_documentConfig);
    }
    if (!forceRecreate) {
      final cached = _documentCache[storage];
      if (cached != null) return cached;
    }
    final system = TypedDirectoryFileSystem<NoteFile>.build(
      _documentConfig,
      onEncode: encodeNoteFile,
      onDecode: decodeNoteFile,
      onCreate:
          storage is RemoteStorage && storage.isConnectionEncryptionEnabled
          ? (data) => addConnectionPasswordToNoteFile(storage, data)
          : null,
      storage: storage,
      useAndroidSaf: true,
    );
    _documentCache[storage] = system;
    return system;
  }

  ExternalStorage? _cacheAllStorage(ExternalStorage? storage, String variant) {
    if (storage is! RemoteStorage) {
      return storage;
    }
    return storage.copyWith.pinnedPaths.put(variant, ['/']);
  }

  TypedKeyFileSystem<NoteData> buildTemplateSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    if (storage?.paths[_templateConfig.currentPathVariant] == '') {
      return TemplateFileSystem.disabled(_templateConfig);
    }
    if (!forceRecreate) {
      final cached = _templateCache[storage];
      if (cached != null) return cached;
    }
    final system = TypedKeyFileSystem.build(
      _templateConfig,
      onEncode: encodeNoteData,
      onDecode: (data) => decodeConnectionNoteData(storage, data),
      onCreate: (data) => addConnectionPasswordToNoteData(storage, data),
      storage: _cacheAllStorage(storage, _templateConfig.variant),
      useAndroidSaf: true,
    );
    _templateCache[storage] = system;
    return system;
  }

  TypedKeyFileSystem<NoteData> buildPackSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    if (storage?.paths[_packConfig.currentPathVariant] == '') {
      return PackFileSystem.disabled(_packConfig);
    }
    if (!forceRecreate) {
      final cached = _packCache[storage];
      if (cached != null) return cached;
    }
    final system = TypedKeyFileSystem.build(
      _packConfig,
      onEncode: encodeNoteData,
      onDecode: (data) => decodeConnectionNoteData(storage, data),
      onCreate: (data) => addConnectionPasswordToNoteData(storage, data),
      storage: _cacheAllStorage(storage, _packConfig.variant),
      useAndroidSaf: true,
    );
    _packCache[storage] = system;
    return system;
  }

  DocumentStateFileSystem buildDocumentStateSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    final key = storage;
    if (!forceRecreate) {
      final cached = _documentStateCache[key];
      if (cached != null) return cached;
    }
    final variant = _documentStateConfig.currentPathVariant;
    if (storage is RemoteStorage && (storage.paths[variant] ?? '').isEmpty) {
      storage = storage.copyWith.paths.put(variant, _documentStatesDirectory);
    }
    final system = TypedKeyFileSystem.build(
      _documentStateConfig,
      onEncode: encodePersistedDocumentState,
      onDecode: decodePersistedDocumentState,
      storage: _cacheAllStorage(storage, _documentStateConfig.variant),
      useAndroidSaf: true,
    );
    _documentStateCache[key] = system;
    return system;
  }

  DirectoryFileSystem buildBackupSystem(
    ExternalStorage storage, {
    bool forceRecreate = false,
  }) {
    if (!forceRecreate) {
      final cached = _backupCache[storage];
      if (cached != null) return cached;
    }
    final backupStorage = storage.copyWith(
      paths: {...storage.paths, _backupConfig.variant: 'Backups'},
    );
    final system = DirectoryFileSystem.fromPlatform(
      _backupConfig,
      storage: backupStorage,
      useIsolates: true,
      useAndroidSaf: true,
    );
    _backupCache[storage] = system;
    return system;
  }

  DocumentFileSystem buildDefaultDocumentSystem({bool forceRecreate = false}) =>
      buildDocumentSystem(
        settingsCubit.state.getDefaultRemote(),
        forceRecreate,
      );

  Map<String, DocumentFileSystem> buildAllDocumentSystems({
    bool includeLocal = true,
    bool forceRecreate = false,
  }) {
    final map = <String, DocumentFileSystem>{};
    if (includeLocal) {
      map[''] = buildDocumentSystem(null, forceRecreate);
    }
    for (final remote in settingsCubit.state.connections) {
      map[remote.identifier] = buildDocumentSystem(remote, forceRecreate);
    }
    return map;
  }

  TemplateFileSystem buildDefaultTemplateSystem({bool forceRecreate = false}) =>
      buildTemplateSystem(
        settingsCubit.state.getDefaultRemote(),
        forceRecreate,
      );

  PackFileSystem buildDefaultPackSystem({bool forceRecreate = false}) =>
      buildPackSystem(settingsCubit.state.getDefaultRemote(), forceRecreate);

  Future<String> createPack(
    NoteData pack, {
    String? name,
    ExternalStorage? storage,
  }) async {
    final fallback = pack.name?.trim().isNotEmpty == true ? pack.name! : 'pack';
    var fileName = name?.trim().isNotEmpty == true ? name! : fallback;
    if (!fileName.endsWith('.bfly')) fileName = '$fileName.bfly';
    final fileSystem = buildPackSystem(storage);
    await fileSystem.initialize();
    await fileSystem.createFile(fileName, pack);
    invalidateToolPresets();
    final files = await fileSystem.getFiles();
    return files
            .where((file) => file.pathWithoutLeadingSlash == fileName)
            .firstOrNull
            ?.path ??
        fileName;
  }

  Future<PackItem<T>?> findPack<T extends PackAsset>(
    NamedItem<T>? Function(NoteData) test, [
    ExternalStorage? storage,
  ]) async {
    for (final (name, pack) in await getCoreAndUserPacks(storage)) {
      final palette = test(pack);
      if (palette == null) continue;
      return palette.toPack(pack, name);
    }
    return null;
  }

  NoteData _userCorePack(NoteData? pack, NoteData core) {
    if (pack == null) {
      final empty = NoteData(Archive(), parent: core);
      final metadata = core.getMetadata();
      return metadata == null ? empty : empty.setMetadata(metadata);
    }
    final migrated = DocumentDefaults.migrateCoreToolPresets(pack);
    return NoteData(migrated.archive, state: migrated.state, parent: core);
  }

  Future<List<(String, NoteData)>> getCoreAndUserPacks([
    ExternalStorage? storage,
  ]) async {
    final corePack = await DocumentDefaults.getCorePack();
    final system = buildPackSystem(storage);
    await system.initialize();
    final files = await system.getFiles();
    final packs = <(String, NoteData)>[];
    (String, NoteData)? userCorePack;
    for (final file in files) {
      final pack = file.data!;
      final item = (file.pathWithoutLeadingSlash, pack);
      if (item.$1 == kCorePackFileName) {
        userCorePack = (item.$1, _userCorePack(pack, corePack));
      } else {
        packs.add(item);
      }
    }
    return [
      userCorePack ?? (kCorePackFileName, _userCorePack(null, corePack)),
      ...packs,
    ];
  }

  Future<PackItem<text.TextStyleSheet>?> findDefaultStyleSheet([
    ExternalStorage? storage,
  ]) => findPack((pack) => pack.getNamedStyles().firstOrNull, storage);

  Future<PackItem<ColorPalette>?> findDefaultPalette([
    ExternalStorage? storage,
  ]) => findPack((pack) => pack.getNamedPalettes().firstOrNull, storage);

  Future<NoteData?> updatePack(
    PackAssetLocation location,
    NoteData? Function(NoteData existing) edit, {
    PackFileSystem? system,
  }) {
    // A pin, preset and component can all change the same archive.
    final store = system ?? buildDefaultPackSystem();
    final lock = _packEditLocks[store] ??= Lock();
    return lock.synchronized(() async {
      await store.initialize();
      final existing = await store.getFile(location.namespace);
      final current = location.namespace == kCorePackFileName
          ? _userCorePack(existing, await DocumentDefaults.getCorePack())
          : existing;
      if (current == null) return null;
      final updated = edit(current);
      if (updated == null) return null;
      if (existing == null) {
        await store.createFile(location.namespace, updated);
      } else {
        await store.updateFile(location.namespace, updated);
      }
      invalidateToolPresets();
      return updated;
    });
  }

  /// Returns loaded presets synchronously and shares pending loads.
  FutureOr<Tool?> getToolPreset(PackAssetLocation location) {
    location = normalizeToolPresetLocation(location);
    final system = buildDefaultPackSystem();
    final cache = _toolPresetCache.putIfAbsent(system, () => {});
    if (cache.containsKey(location)) return cache[location];

    late final Future<Tool?> loading;
    loading = _loadToolPreset(system, location).then(
      (result) {
        if (identical(_toolPresetCache[system], cache) &&
            identical(cache[location], loading)) {
          cache[location] = result.$1;
          _toolPresetPackNames.putIfAbsent(
            system,
            () => {},
          )[location.namespace] = result.$2;
        }
        return result.$1;
      },
      onError: (Object error, StackTrace stack) {
        if (identical(cache[location], loading)) cache.remove(location);
        Error.throwWithStackTrace(error, stack);
      },
    );
    cache[location] = loading;
    return loading;
  }

  String getToolPresetPackName(PackAssetLocation location) =>
      _toolPresetPackNames[buildDefaultPackSystem()]?[location.namespace] ??
      getPackDisplayName(null, location.namespace);

  Future<(Tool?, String)> _loadToolPreset(
    PackFileSystem system,
    PackAssetLocation location,
  ) async {
    await system.initialize();
    var pack = await system.getFile(location.namespace);
    if (location.namespace == kCorePackFileName) {
      pack = _userCorePack(pack, await DocumentDefaults.getCorePack());
    }
    return (
      pack?.getToolPreset(location.key),
      getPackDisplayName(pack, location.namespace),
    );
  }

  void invalidateToolPresets() {
    _toolPresetCache.clear();
    _toolPresetPackNames.clear();
  }

  void removeCachedDocumentSystem(ExternalStorage? storage) {
    _documentCache.remove(storage);
  }

  void removeCachedTemplateSystem(ExternalStorage? storage) {
    _templateCache.remove(storage);
  }

  void removeCachedPackSystem(ExternalStorage? storage) {
    _packCache.remove(storage);
    invalidateToolPresets();
  }

  void removeCachedDocumentStateSystem(ExternalStorage? storage) {
    _documentStateCache.remove(storage);
  }

  void removeCachedBackupSystem(ExternalStorage? storage) {
    _backupCache.remove(storage);
  }

  void removeCachedFileSystem(ExternalStorage? storage) {
    removeCachedDocumentSystem(storage);
    removeCachedTemplateSystem(storage);
    removeCachedPackSystem(storage);
    removeCachedDocumentStateSystem(storage);
    removeCachedBackupSystem(storage);
  }
}
