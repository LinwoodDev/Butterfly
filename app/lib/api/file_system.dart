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
    final bytes = utf8.encode(storage.identifier);
    final directory = base64.encode(bytes);
    path += '/Remotes/$directory';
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

typedef _UserPacksResult = ({
  List<FileSystemFile<NoteData>> files,
  bool complete,
});

class _InvalidatingPackFileSystem extends TypedKeyFileSystem<NoteData> {
  final void Function(PackFileSystem system) onInvalidate;

  _InvalidatingPackFileSystem(
    super.fileSystem, {
    required super.config,
    required super.onEncode,
    required super.onDecode,
    super.onCreate,
    required this.onInvalidate,
  }) : super.raw();

  @override
  Future<void> updateFile(String key, NoteData data) async {
    try {
      await super.updateFile(key, data);
    } finally {
      onInvalidate(this);
    }
  }

  @override
  Future<void> deleteFile(String key) async {
    try {
      await super.deleteFile(key);
    } finally {
      onInvalidate(this);
    }
  }

  @override
  Future<void> reset() async {
    try {
      await super.reset();
    } finally {
      onInvalidate(this);
    }
  }

  @override
  Future<void> saveAbsolute(String path, Uint8List bytes) async {
    try {
      await super.saveAbsolute(path, bytes);
    } finally {
      onInvalidate(this);
    }
  }
}

Future<FileSystemEntity<NoteFile>?> renameDocumentAsset(
  DocumentFileSystem fileSystem,
  SettingsCubit settingsCubit,
  FileSystemEntity<NoteFile> asset,
  String name,
) async {
  var path = fileSystem.convertNameToFileSystem(
    name: name,
    suffix: asset is FileSystemFile<NoteFile> && asset.fileExtension.isNotEmpty
        ? '.${asset.fileExtension}'
        : null,
    directory: asset.location.parent,
  );
  if (fileSystem.normalizePath(path) == fileSystem.normalizePath(asset.path)) {
    return asset;
  }
  path = await fileSystem.findAvailableName(path);
  final renamed = await fileSystem.moveAsset(asset.path, path);
  if (renamed == null) return null;
  await settingsCubit.moveAssetReferences(
    asset.location,
    renamed.location,
    directory: asset is FileSystemDirectory<NoteFile>,
  );
  return renamed;
}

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

final PasswordStorage passwordStorage = SecureStoragePasswordStorage();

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

class ButterflyFileSystem {
  // ignore: unused_field
  final BuildContext _context;
  final SettingsCubit settingsCubit;
  final FileSystemConfig _documentConfig,
      _templateConfig,
      _packConfig,
      _documentStateConfig,
      _backupConfig;

  final _documentCache = <String, DocumentFileSystem>{};
  final _templateCache = <String, TemplateFileSystem>{};
  final _packCache = <String, PackFileSystem>{};
  final _userPacksCache = <PackFileSystem, List<FileSystemFile<NoteData>>>{};
  final _userPacksPending = <PackFileSystem, Future<_UserPacksResult>>{};
  final _coreAndUserPacksCache = <PackFileSystem, List<(String, NoteData)>>{};
  final _coreAndUserPacksPending =
      <PackFileSystem, Future<List<(String, NoteData)>>>{};
  final _toolPresetCache =
      <PackFileSystem, Map<PackAssetLocation, FutureOr<Tool?>>>{};
  final _toolPresetPackNames = <PackFileSystem, Map<String, String>>{};
  final _packSystemStorageKeys = <PackFileSystem, String>{};
  final _documentStateCache = <String, DocumentStateFileSystem>{};
  final _backupCache = <String, DirectoryFileSystem>{};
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
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
        defaultStorageKey: 'defaultPack',
      ),
      _documentStateConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'documentstates',
        variant: 'documentstates',
        getDirectory: _getRemoteDirectory('DocumentStates'),
        database: _database,
        databaseVersion: _databaseVersion,
        onDatabaseUpgrade: _upgradeDatabase,
      ),
      _backupConfig = FileSystemConfig(
        passwordStorage: passwordStorage,
        storeName: 'backups',
        variant: 'backups',
        getDirectory: _getRemoteDirectory('Backups'),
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
      final previousRemotes = {
        for (final remote in previousState.connections)
          remote.identifier: remote,
      };
      final currentRemotes = {
        for (final remote in state.connections) remote.identifier: remote,
      };
      for (final entry in previousRemotes.entries) {
        if (!currentRemotes.containsKey(entry.key) ||
            currentRemotes[entry.key] != entry.value) {
          removeCachedFileSystem(entry.value);
        }
      }
      for (final entry in currentRemotes.entries) {
        if (!previousRemotes.containsKey(entry.key)) {
          invalidatePackStorage(entry.value);
        }
      }
      if (previousState.documentPath != state.documentPath) {
        removeCachedFileSystem(null);
      }
      if (previousState.inputConfiguration != state.inputConfiguration ||
          previousState.defaultRemote != state.defaultRemote) {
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
    invalidatePacks();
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

  String _cacheKey(ExternalStorage? storage) => storage?.identifier ?? '';

  TypedDirectoryFileSystem<NoteFile> buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    if (storage?.paths[_documentConfig.currentPathVariant] == '') {
      return DocumentFileSystem.disabled(_documentConfig);
    }
    final key = _cacheKey(storage);
    if (!forceRecreate) {
      final cached = _documentCache[key];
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
    _documentCache[key] = system;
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
    final key = _cacheKey(storage);
    if (!forceRecreate) {
      final cached = _templateCache[key];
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
    _templateCache[key] = system;
    return system;
  }

  bool _isPackSystemDisabled(ExternalStorage? storage) =>
      storage?.paths[_packConfig.currentPathVariant] == '';

  TypedKeyFileSystem<NoteData> buildPackSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    if (_isPackSystemDisabled(storage)) {
      return PackFileSystem.disabled(_packConfig);
    }
    final key = _cacheKey(storage);
    if (!forceRecreate) {
      final cached = _packCache[key];
      if (cached != null) return cached;
    } else {
      final previous = _packCache[key];
      if (previous != null) _invalidatePackSystem(previous);
    }
    final keySystem = KeyFileSystem.fromPlatform(
      _packConfig,
      storage: _cacheAllStorage(storage, _packConfig.variant),
      useAndroidSaf: true,
    );
    final system = _InvalidatingPackFileSystem(
      keySystem,
      config: _packConfig,
      onEncode: encodeNoteData,
      onDecode: (data) => decodeConnectionNoteData(storage, data),
      onCreate: (data) => addConnectionPasswordToNoteData(storage, data),
      onInvalidate: _invalidatePackSystem,
    );
    _packCache[key] = system;
    return system;
  }

  DocumentStateFileSystem buildDocumentStateSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) {
    final key = _cacheKey(storage);
    if (!forceRecreate) {
      final cached = _documentStateCache[key];
      if (cached != null) return cached;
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
    final key = _cacheKey(storage);
    if (!forceRecreate) {
      final cached = _backupCache[key];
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
    _backupCache[key] = system;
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
    try {
      await fileSystem.createFile(fileName, pack);
    } finally {
      _invalidatePackSystem(fileSystem);
    }
    final files = await getUserPacks(storage);
    return files
            .where((file) => file.pathWithoutLeadingSlash == fileName)
            .firstOrNull
            ?.path ??
        fileName;
  }

  Future<_UserPacksResult> _loadUserPacks(PackFileSystem system) async {
    var complete = true;
    try {
      await system.initialize();
    } on NetworkException {
      if (system.remoteSystem == null) rethrow;
      complete = false;
    }
    final keys = await system.getKeys();
    if (system.remoteSystem case final remote? when !remote.isOnline) {
      complete = false;
    }
    final files = <FileSystemFile<NoteData>>[];
    for (final rawKey in keys) {
      try {
        final key = system.normalizePath(rawKey);
        final data = await system.getFile(key);
        if (data == null) {
          complete = false;
          continue;
        }
        files.add(
          FileSystemFile(
            AssetLocation(path: key, remote: system.storage?.identifier ?? ''),
            data: data,
          ),
        );
      } catch (_) {
        complete = false;
      }
    }
    if (system.remoteSystem case final remote? when !remote.isOnline) {
      complete = false;
    }
    return (files: files, complete: complete);
  }

  Future<_UserPacksResult> _getUserPacksEntry(
    PackFileSystem system,
    String storageKey,
  ) {
    final cached = _userPacksCache[system];
    if (cached != null) {
      return Future.value((files: cached, complete: true));
    }
    final pending = _userPacksPending[system];
    if (pending != null) return pending;

    _packSystemStorageKeys[system] = storageKey;
    late final Future<_UserPacksResult> loading;
    loading = _loadUserPacks(system).then(
      (result) {
        final frozen = List<FileSystemFile<NoteData>>.unmodifiable(
          result.files,
        );
        if (identical(_userPacksPending[system], loading)) {
          _userPacksPending.remove(system);
          if (result.complete) {
            _userPacksCache[system] = frozen;
          } else {
            _pruneStorageKey(system);
          }
        }
        return (files: frozen, complete: result.complete);
      },
      onError: (Object error, StackTrace stack) {
        if (identical(_userPacksPending[system], loading)) {
          _userPacksPending.remove(system);
          _pruneStorageKey(system);
        }
        Error.throwWithStackTrace(error, stack);
      },
    );
    _userPacksPending[system] = loading;
    return loading;
  }

  Future<List<FileSystemFile<NoteData>>> getUserPacks([
    ExternalStorage? storage,
  ]) {
    if (_isPackSystemDisabled(storage)) {
      return Future.value(const <FileSystemFile<NoteData>>[]);
    }
    final system = buildPackSystem(storage);
    final cached = _userPacksCache[system];
    if (cached != null) return Future.value(cached);
    return _getUserPacksEntry(
      system,
      _cacheKey(storage),
    ).then((result) => result.files);
  }

  Future<List<FileSystemFile<NoteData>>> getDefaultUserPacks() =>
      getUserPacks(settingsCubit.state.getDefaultRemote());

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

  Future<List<(String, NoteData)>> _buildCoreAndUserPacks(
    List<FileSystemFile<NoteData>> files,
  ) async {
    final corePack = await DocumentDefaults.getCorePack();
    NoteData createUserCorePack() {
      var pack = NoteData(Archive(), parent: corePack);
      final metadata = corePack.getMetadata();
      if (metadata != null) {
        pack = pack.setMetadata(metadata);
      }
      return pack;
    }

    final packs = <(String, NoteData)>[];
    (String, NoteData)? userCorePack;
    for (final file in files) {
      final pack = file.data!;
      final item = (file.pathWithoutLeadingSlash, pack);
      if (item.$1 == kCorePackFileName) {
        userCorePack = (
          item.$1,
          NoteData(
            DocumentDefaults.migrateCoreToolPresets(pack).archive,
            parent: corePack,
          ),
        );
      } else {
        packs.add(item);
      }
    }
    return List<(String, NoteData)>.unmodifiable([
      userCorePack ?? (kCorePackFileName, createUserCorePack()),
      ...packs,
    ]);
  }

  Future<List<(String, NoteData)>> getCoreAndUserPacks([
    ExternalStorage? storage,
  ]) {
    if (_isPackSystemDisabled(storage)) {
      return _buildCoreAndUserPacks(const []);
    }
    final system = buildPackSystem(storage);
    final cached = _coreAndUserPacksCache[system];
    if (cached != null) return Future.value(cached);
    final pending = _coreAndUserPacksPending[system];
    if (pending != null) return pending;

    final storageKey = _cacheKey(storage);
    _packSystemStorageKeys[system] = storageKey;
    late final Future<List<(String, NoteData)>> loading;
    loading = _getUserPacksEntry(system, storageKey)
        .then((entry) async {
          final packs = await _buildCoreAndUserPacks(entry.files);
          if (identical(_coreAndUserPacksPending[system], loading)) {
            _coreAndUserPacksPending.remove(system);
            if (entry.complete) {
              _coreAndUserPacksCache[system] = packs;
            } else {
              _pruneStorageKey(system);
            }
          }
          return packs;
        })
        .then(
          (packs) => packs,
          onError: (Object error, StackTrace stack) {
            if (identical(_coreAndUserPacksPending[system], loading)) {
              _coreAndUserPacksPending.remove(system);
              _pruneStorageKey(system);
            }
            Error.throwWithStackTrace(error, stack);
          },
        );
    _coreAndUserPacksPending[system] = loading;
    return loading;
  }

  Future<PackItem<text.TextStyleSheet>?> findDefaultStyleSheet([
    ExternalStorage? storage,
  ]) => findPack((pack) => pack.getNamedStyles().firstOrNull, storage);

  Future<PackItem<ColorPalette>?> findDefaultPalette([
    ExternalStorage? storage,
  ]) => findPack((pack) => pack.getNamedPalettes().firstOrNull, storage);

  Future<void> updatePack(PackAssetLocation location, NoteData newPack) async {
    final system = buildDefaultPackSystem();
    await system.initialize();
    final existing = await system.getFile(location.namespace);
    try {
      if (existing == null) {
        await system.createFile(location.namespace, newPack);
      } else {
        await system.updateFile(location.namespace, newPack);
      }
    } finally {
      _invalidatePackSystem(system);
    }
  }

  /// Returns loaded presets synchronously and shares pending loads.
  FutureOr<Tool?> getToolPreset(PackAssetLocation location) {
    location = normalizeToolPresetLocation(location);
    final defaultRemote = settingsCubit.state.getDefaultRemote();
    if (_isPackSystemDisabled(defaultRemote)) {
      if (location.namespace != kCorePackFileName) return null;
      return DocumentDefaults.getCorePack().then(
        (corePack) => corePack.getToolPreset(location.key),
      );
    }
    final system = buildDefaultPackSystem();
    _packSystemStorageKeys[system] = _cacheKey(defaultRemote);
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
        if (identical(cache[location], loading)) {
          cache.remove(location);
          if (cache.isEmpty && identical(_toolPresetCache[system], cache)) {
            _toolPresetCache.remove(system);
            _pruneStorageKey(system);
          }
        }
        Error.throwWithStackTrace(error, stack);
      },
    );
    cache[location] = loading;
    return loading;
  }

  String getToolPresetPackName(PackAssetLocation location) {
    if (_isPackSystemDisabled(settingsCubit.state.getDefaultRemote())) {
      return getPackDisplayName(null, location.namespace);
    }
    return _toolPresetPackNames[buildDefaultPackSystem()]?[location
            .namespace] ??
        getPackDisplayName(null, location.namespace);
  }

  Future<(Tool?, String)> _loadToolPreset(
    PackFileSystem system,
    PackAssetLocation location,
  ) async {
    NoteData? pack;
    final cachedUserPacks = _userPacksCache[system];
    if (cachedUserPacks != null) {
      final target = system.normalizeRelativePath(location.namespace);
      for (final file in cachedUserPacks) {
        if (file.pathWithoutLeadingSlash == target) {
          pack = file.data;
          break;
        }
      }
    } else {
      await system.initialize();
      pack = await system.getFile(location.namespace);
    }
    if (location.namespace == kCorePackFileName) {
      pack = NoteData(
        pack == null
            ? Archive()
            : DocumentDefaults.migrateCoreToolPresets(pack).archive,
        parent: await DocumentDefaults.getCorePack(),
      );
    }
    return (
      pack?.getToolPreset(location.key),
      getPackDisplayName(pack, location.namespace),
    );
  }

  @visibleForTesting
  int get debugPackCacheEntryCount => <PackFileSystem>{
    ..._userPacksCache.keys,
    ..._userPacksPending.keys,
    ..._coreAndUserPacksCache.keys,
    ..._coreAndUserPacksPending.keys,
    ..._toolPresetCache.keys,
    ..._toolPresetPackNames.keys,
    ..._packSystemStorageKeys.keys,
  }.length;

  void _pruneStorageKey(PackFileSystem system) {
    if (!_userPacksCache.containsKey(system) &&
        !_userPacksPending.containsKey(system) &&
        !_coreAndUserPacksCache.containsKey(system) &&
        !_coreAndUserPacksPending.containsKey(system) &&
        !_toolPresetCache.containsKey(system) &&
        !_toolPresetPackNames.containsKey(system)) {
      _packSystemStorageKeys.remove(system);
    }
  }

  void _invalidatePackSystem(PackFileSystem system) {
    _userPacksCache.remove(system);
    _userPacksPending.remove(system);
    _coreAndUserPacksCache.remove(system);
    _coreAndUserPacksPending.remove(system);
    _toolPresetCache.remove(system);
    _toolPresetPackNames.remove(system);
    _packSystemStorageKeys.remove(system);
  }

  void invalidatePackStorage(ExternalStorage? storage) {
    final key = _cacheKey(storage);
    final cached = _packCache[key];
    if (cached != null) {
      _invalidatePackSystem(cached);
    }
    final matching = _packSystemStorageKeys.entries
        .where((entry) => entry.value == key)
        .map((entry) => entry.key)
        .toList();
    for (final system in matching) {
      _invalidatePackSystem(system);
    }
  }

  void invalidatePacks() {
    _userPacksCache.clear();
    _userPacksPending.clear();
    _coreAndUserPacksCache.clear();
    _coreAndUserPacksPending.clear();
    _toolPresetCache.clear();
    _toolPresetPackNames.clear();
    _packSystemStorageKeys.clear();
  }

  void invalidateToolPresets() {
    final affected = <PackFileSystem>{
      ..._toolPresetCache.keys,
      ..._toolPresetPackNames.keys,
    };
    _toolPresetCache.clear();
    _toolPresetPackNames.clear();
    for (final system in affected) {
      _pruneStorageKey(system);
    }
  }

  void removeCachedDocumentSystem(ExternalStorage? storage) {
    final key = _cacheKey(storage);
    _documentCache.remove(key);
  }

  void removeCachedTemplateSystem(ExternalStorage? storage) {
    final key = _cacheKey(storage);
    _templateCache.remove(key);
  }

  void removeCachedPackSystem(ExternalStorage? storage) {
    final key = _cacheKey(storage);
    final removed = _packCache.remove(key);
    if (removed != null) {
      _invalidatePackSystem(removed);
    }
    invalidatePackStorage(storage);
  }

  void removeCachedDocumentStateSystem(ExternalStorage? storage) {
    final key = _cacheKey(storage);
    _documentStateCache.remove(key);
  }

  void removeCachedBackupSystem(ExternalStorage? storage) {
    final key = _cacheKey(storage);
    _backupCache.remove(key);
  }

  void removeCachedFileSystem(ExternalStorage? storage) {
    removeCachedDocumentSystem(storage);
    removeCachedTemplateSystem(storage);
    removeCachedPackSystem(storage);
    removeCachedDocumentStateSystem(storage);
    removeCachedBackupSystem(storage);
  }
}
