import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/services/sync.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Context extends Fake implements BuildContext {}

class _Loopback extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const base = '/Butterfly';
  const note = '/Documents/Note.bfly';
  const backup = '/Backups/Backup.zip';
  final tree = <String, String?>{};
  final log = <String>[];
  final tags = <String, String>{};
  late HttpServer server;
  late DavRemoteStorage storage;
  late ButterflyFileSystem files;
  late DocumentStateFileSystem stateSystem;
  late RemoteFileSystem state;
  final pathKey = documentStatePathKey(
    const AssetLocation(remote: 'remote', path: '/Note.bfly'),
    remoteStorage: true,
  );
  final hash = documentStateContentHash(utf8.encode('note bytes'));
  final contentKey = documentStateContentKey(hash);

  String entry(String path) {
    final value = tree[path];
    final href = path.split('/').map(Uri.encodeComponent).join('/');
    return '''<d:response><d:href>$href</d:href><d:propstat><d:prop>
    <d:resourcetype>${value == null ? '<d:collection/>' : ''}</d:resourcetype>
    ${tags[path] == null ? '' : '<d:getetag>${tags[path]}</d:getetag>'}
    ${value == null ? '' : '<d:getlastmodified>Wed, 01 Jan 2025 00:00:00 GMT</d:getlastmodified>'}
    <d:getcontentlength>${value?.length ?? 0}</d:getcontentlength>
    </d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response>''';
  }

  Future<void> handle(HttpRequest req) async {
    final path = Uri.decodeComponent(req.uri.path)
        .replaceAll(RegExp(r'/+$'), '');
    final parent = path.substring(0, path.lastIndexOf('/'));
    final content = await utf8.decoder.bind(req).join();
    final response = req.response;
    switch (req.method) {
      case 'GET':
        response.statusCode = tree.containsKey(path) ? 200 : 404;
        if (tags[path] case final tag?) {
          response.headers.set(HttpHeaders.etagHeader, tag);
        }
        if (tree[path] != null) response.write(tree[path]!);
      case 'PROPFIND':
        if (path.endsWith('/path/incomplete')) {
          response.statusCode = 207;
          response.write('<d:multistatus xmlns:d="DAV:"/>');
          break;
        }
        if (!tree.containsKey(path)) {
          response.statusCode = 404;
          break;
        }
        response.statusCode = 207;
        response.write('<d:multistatus xmlns:d="DAV:">${entry(path)}');
        if (req.headers.value('depth') == '1') {
          for (final child in tree.keys.where(
            (key) =>
                key.startsWith('$path/') &&
                !key.substring(path.length + 1).contains('/'),
          )) {
            response.write(entry(child));
          }
        }
        response.write('</d:multistatus>');
      case 'MKCOL':
        response.statusCode = tree.containsKey(path)
            ? 405
            : tree.containsKey(parent)
            ? 201
            : 404;
        if (response.statusCode == 201) tree[path] = null;
      case 'PUT':
        final match = req.headers.value(HttpHeaders.ifMatchHeader);
        if ((match != null && tags[path] != match) ||
            (tree.containsKey(path) &&
                req.headers.value('If-None-Match') == '*')) {
          response.statusCode = 412;
        } else {
          response.statusCode = tree.containsKey(parent) ? 201 : 404;
        }
        if (response.statusCode == 201) {
          tree[path] = content;
          tags[path] = '"revision-${log.length}"';
          response.headers.set(HttpHeaders.etagHeader, tags[path]!);
        }
      default:
        response.statusCode = 405;
    }
    log.add('${req.method} $path ${response.statusCode}');
    await response.close();
  }

  T open<T>(T Function() build) =>
      HttpOverrides.runWithHttpOverrides(build, _Loopback());
  setUp(() async {
    final temp = await Directory.systemTemp.createTemp('issue1439-');
    final prev = overrideButterflyDirectory;
    overrideButterflyDirectory = temp.path;
    addTearDown(() async {
      overrideButterflyDirectory = prev;
      await temp.delete(recursive: true);
    });
    FlutterSecureStorage.setMockInitialValues({});
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    log.clear();
    tags.clear();
    tree
      ..clear()
      ..addAll({
        base: null,
        '$base/Templates': null,
        '$base/Packs': null,
        '$base/Templates/T.bfly': 'template',
        '$base/Packs/P.bfly': 'pack',
        '$base/Documents': null,
        '$base/Backups': null,
        '$base$note': 'note bytes',
        '$base$backup': 'archive bytes',
      });
    server.listen(handle);
    storage = DavRemoteStorage(
      name: 'remote',
      username: 'test',
      url: 'http://127.0.0.1:${server.port}',
      paths: const {
        '': 'Butterfly',
        'documents': 'Documents',
        'templates': 'Templates',
        'packs': 'Packs',
      },
      pinnedPaths: const {
        'documents': ['/'],
      },
    );
    SharedPreferences.setMockInitialValues({
      'connections': [storage.toJson()],
    });
    final settings = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settings.close);
    files = ButterflyFileSystem(_Context(), settings);
    addTearDown(files.dispose);
    storage = settings.getRemote(storage.identifier)! as DavRemoteStorage;
    stateSystem = open(() => files.buildDocumentStateSystem(storage));
    state = stateSystem.remoteSystem!;
    addTearDown(() => state.client.close(force: true));
  });

  for (final refresh in [false, true]) {
    test(
      'an unpinned edit keeps both copies after a concurrent change (cache refreshed: $refresh)',
      () async {
        final remote = storage.copyWith(pinnedPaths: {});
        final sync = open(() => RemoteSync(files, remote));
        addTearDown(sync.dispose);
        final system = sync.documentSystem;
        final docs = system.remoteSystem!;
        for (final fs in [
          docs,
          sync.documentStateSystem.remoteSystem!,
          sync.templateSystem.remoteSystem!,
          sync.packSystem.remoteSystem!,
        ]) {
          addTearDown(() => fs.client.close(force: true));
        }
        const location = AssetLocation(remote: 'remote', path: '/Note.bfly');
        const path = '$base$note';
        tags[path] = '"one"';
        final opened =
            await system.getAsset(location.path) as FileSystemFile<NoteFile>;
        final baseHash = documentStateContentHash(opened.data!.data);
        tree[path] = 'other device';
        tags[path] = '"two"';
        if (refresh) await docs.pullFromRemote(location.path);
        sync.setOnlineStatus(false);
        await system.saveFileStream(
          location,
          Stream.value(utf8.encode('my edit')),
          baseContentHash: baseHash,
        );
        sync.setOnlineStatus(true);
        await sync.sync();
        expect(tree[path], 'other device');
        final entry = sync.state.entries.singleWhere(
          (e) => e.type == .documents,
        );
        expect(entry.path, location.path);
        expect(entry.file, isNull);
        expect(entry.summary.status, FileSyncStatus.conflict);
        expect(entry.summary.failed, isFalse);
        expect(sync.state.totalPendingFiles, 1);
        expect(
          sync.state.conflicts[SyncFileSystemType.documents]!.single.localData,
          utf8.encode('my edit'),
        );
        expect(sync.state.lastError, isNull);
        expect(
          log.where((x) => x.startsWith('PUT $path ')),
          refresh ? isEmpty : ['PUT $path 412'],
        );
        final result = await sync.resolveConflict(
          .documents,
          location.path,
          .keepBoth,
        );
        expect(result.success, isTrue);
        expect(tree[path], 'other device');
        final copy = tree.keys.singleWhere((k) => tree[k] == 'my edit');
        expect(copy, endsWith('.bfly'));
        expect(await docs.operationsStream.first, isEmpty);
        expect(sync.state.hasConflicts, isFalse);
        expect(sync.state.totalPendingFiles, 0);
      },
    );
  }

  test('Nextcloud syncs escaped note names and padded state keys', () async {
    tree['$base/Documents/R&D.bfly'] = 'remote note';
    final sync = open(() => RemoteSync(files, storage));
    addTearDown(sync.dispose);
    final docs = sync.documentSystem.remoteSystem!;
    for (final fs in [
      docs,
      sync.templateSystem.remoteSystem!,
      sync.packSystem.remoteSystem!,
    ]) {
      addTearDown(() => fs.client.close(force: true));
    }
    expect(pathKey, endsWith('='));
    const saved = PersistedDocumentState(pageName: 'Page 1');
    await DocumentStateService(stateSystem)
        .save(saved, pathKey: pathKey, persistentChanged: true);
    await sync.sync();
    expect(sync.status, SyncStatus.synced, reason: sync.state.lastError);
    expect(tree['$base/DocumentStates/$pathKey'], jsonEncode(saved));
    final note = File(await docs.getAbsolutePath('/R&D.bfly'));
    expect(await note.readAsString(), 'remote note');

    tree['$base/Documents/A+B.bfly'] = 'another note';
    log.clear();
    await sync.sync();
    expect(sync.status, SyncStatus.synced, reason: sync.state.lastError);
    final added = File(await docs.getAbsolutePath('/A+B.bfly'));
    expect(await added.readAsString(), 'another note');
    expect(log.where((line) => line.startsWith('PUT ')), isEmpty);
  });

  test('a fresh full sync keeps each category in its own cache', () async {
    final sync = open(() => RemoteSync(files, storage));
    addTearDown(sync.dispose);
    final docs = sync.documentSystem.remoteSystem!;
    final packs = sync.packSystem.remoteSystem!;
    final templates = sync.templateSystem.remoteSystem!;
    for (final remote in [docs, packs, templates]) {
      addTearDown(() => remote.client.close(force: true));
    }
    await sync.refreshFiles();
    final results = await sync.sync();
    for (final type in SyncFileSystemType.values) {
      expect(
        results[type]?.isFullySuccessful,
        isTrue,
        reason: '$type: ${sync.state.lastError}',
      );
    }
    expect(tree.containsKey('$base/DocumentStates'), isTrue);
    expect(
      sync.status,
      SyncStatus.synced,
      reason: '${sync.state.lastError} ${sync.state.files}',
    );
    expect(
      (files.settingsCubit.getRemote(storage.identifier)! as RemoteStorage)
          .lastSynced,
      isNotNull,
    );
    expect(
      log.where((x) => x.startsWith('GET ')),
      unorderedEquals([
        'GET $base$note 200',
        'GET $base/Packs/P.bfly 200',
        'GET $base/Templates/T.bfly 200',
      ]),
    );
    expect(
      await File(await docs.getAbsolutePath('/Note.bfly')).readAsString(),
      'note bytes',
    );
    expect(
      await File(await packs.getAbsolutePath('/P.bfly')).readAsString(),
      'pack',
    );
    expect(
      await File(await templates.getAbsolutePath('/T.bfly')).readAsString(),
      'template',
    );
    expect(
      await Directory(await state.getDirectory()).list().toList(),
      isEmpty,
    );
  });

  for (final folder in [null, 'Custom']) {
    final directory = '$base/${folder ?? "DocumentStates"}';
    test('only $directory syncs when documents are not pinned', () async {
      final defaults = storage.copyWith(
        paths: {...storage.paths, 'documentstates': ?folder},
        pinnedPaths: const {},
      );
      final system = open(() => files.buildDocumentStateSystem(defaults, true));
      final remote = system.remoteSystem!;
      addTearDown(() => remote.client.close(force: true));
      tree[directory] = null;
      tree['$directory/path'] = null;
      tree['$directory/$pathKey'] = jsonEncode(
        const PersistedDocumentState(pageName: 'First'),
      );
      expect((await remote.fullSync()).isFullySuccessful, isTrue);
      remote.setOnlineStatus(false);
      expect(
        (await DocumentStateService(system).load(pathKey: pathKey))?.pageName,
        'First',
      );
      expect(log.where((x) => x.startsWith('GET ')), [
        'GET $directory/$pathKey 200',
      ]);
      expect(
        log.every((x) => x.split(' ')[1].startsWith(directory)),
        isTrue,
        reason: '$log',
      );
    });
  }

  test(
    'offline saves reach another connection by path and by content',
    () async {
      state.setOnlineStatus(false);
      const saved = PersistedDocumentState(
        pageName: 'Page 1',
        camera: PersistedCameraState(zoom: 3),
      );
      final service = DocumentStateService(stateSystem);
      await service.save(
        saved,
        pathKey: pathKey,
        contentKey: contentKey,
        persistentChanged: true,
      );
      expect((await service.load(pathKey: pathKey))?.camera.zoom, 3);
      expect(
        (await service.load(
          pathKey: 'path/renamed',
          contentHash: hash,
        ))?.camera.zoom,
        3,
      );
      expect(await service.load(pathKey: 'path/absent'), isNull);
      expect(log, isEmpty);
      state.setOnlineStatus(true);
      await state.operationsStream
          .firstWhere(
            (ops) => ops.isEmpty || ops.any((op) => op.hasPermanentlyFailed),
          )
          .timeout(const Duration(seconds: 5));
      for (final key in [pathKey, contentKey]) {
        expect(
          tree['$base/DocumentStates/$key'],
          jsonEncode(saved),
          reason: '$log',
        );
      }
      expect(
        tree.keys.where(
          (path) =>
              path.startsWith('$base/path') || path.startsWith('$base/content'),
        ),
        isEmpty,
      );
      final tablet = open(
        () => files.buildDocumentStateSystem(storage.copyWith(name: 'tablet')),
      );
      addTearDown(() => tablet.remoteSystem!.client.close(force: true));
      final other = DocumentStateService(tablet);
      final otherKey = documentStatePathKey(
        const AssetLocation(remote: 'tablet', path: '/Note.bfly'),
        remoteStorage: true,
      );
      expect((await other.load(pathKey: otherKey))?.pageName, 'Page 1');
      expect(
        (await other.load(
          pathKey: 'path/incomplete',
          contentHash: hash,
        ))?.camera.zoom,
        3,
      );
      expect(log, contains('GET $base/DocumentStates/$contentKey 200'));
      expect(tree['$base$note'], 'note bytes');
    },
  );

  test(
    'offline updates preserve uncached settings on another device',
    () async {
      final target = '$base/DocumentStates/$pathKey';
      const other = PersistedDocumentState(
        layers: PersistedLayerState(currentCollection: 'server'),
      );
      tree['$base/DocumentStates'] = null;
      tree['$base/DocumentStates/path'] = null;
      tree[target] = jsonEncode(other);
      state.setOnlineStatus(false);
      final service = DocumentStateService(
        stateSystem,
        settingsProvider: () =>
            const DocumentStatePersistenceSettings(layers: false),
      );
      for (final page in ['One', 'Two']) {
        await service.save(
          PersistedDocumentState(pageName: page),
          pathKey: pathKey,
          contentKey: contentKey,
          persistentChanged: true,
        );
      }
      expect(log, isEmpty);
      state.setOnlineStatus(true);
      await state.fullSync();
      expect(log, contains('PUT $target 412'));
      expect(tree[target], jsonEncode(other));
      final remaining = (await state.operationsStream.first).single;
      expect(remaining.path, '/$pathKey');
      expect(remaining.hasPermanentlyFailed, isTrue);
      expect((await stateSystem.getFile(pathKey))?.pageName, 'Two');
      expect(
        jsonDecode(tree['$base/DocumentStates/$contentKey']!)['pageName'],
        'Two',
      );
    },
  );

  test('existing state uploads resume after upgrade without moving cached notes', () async {
    final old =
        '$overrideButterflyDirectory/Remotes/${storage.encodeIdentifier()}/DocumentStates';
    await _saveBeforeUpgrade(storage, old, pathKey, contentKey);
    state.setOnlineStatus(false);
    expect((await state.operationsStream.first).map((e) => e.path), [
      '/$pathKey',
      '/$contentKey',
    ]);
    final cached = File('$old$note');
    expect(await cached.readAsString(), 'other data');
    expect(await state.getCachedContent(note), isNull);
    state.setOnlineStatus(true);
    expect((await state.fullSync()).isFullySuccessful, isTrue, reason: '$log');
    expect(await state.operationsStream.first, isEmpty);
    expect(log.where((e) => e.startsWith('PUT ') && e.endsWith(' 201')), [
      'PUT $base/DocumentStates/$pathKey 201',
      'PUT $base/DocumentStates/$contentKey 201',
    ]);
    for (final key in [pathKey, contentKey]) {
      expect(
        jsonDecode(tree['$base/DocumentStates/$key']!)['pageName'],
        'Latest',
      );
    }
    expect(await cached.readAsString(), 'other data');
    expect(tree['$base$note'], 'note bytes');
    expect(tree.containsKey('$base/DocumentStates$note'), isFalse);
  });

  test(
    'cleanup skips pending uploads and unrelated entries in old caches',
    () async {
      state.setOnlineStatus(false);
      final service = DocumentStateService(stateSystem);
      final expired = PersistedDocumentState(updatedAt: DateTime.utc(2024));
      final bytes = encodePersistedDocumentState(expired);
      await state.cacheContent(note, bytes);
      await state.cacheContent('/path/README', bytes);
      await state.cacheContent(contentKey, bytes);
      await service.save(expired, pathKey: pathKey, persistentChanged: true);
      expect(await service.cleanup(now: DateTime.utc(2027)), 1);
      expect(await stateSystem.getFile(pathKey), expired);
      expect(await stateSystem.getFile('path/README'), expired);
      expect(
        await File(await state.getAbsolutePath(note)).readAsBytes(),
        bytes,
      );
      expect(
        (await state.operationsStream.first).map((op) => (op.type, op.path)),
        [
          (SyncOperationType.update, '/$pathKey'),
          (SyncOperationType.delete, '/$contentKey'),
        ],
      );
    },
  );

  test(
    'an upgrade never replaces state already saved by another device',
    () async {
      final directory = await state.getDirectory();
      await _saveBeforeUpgrade(storage, directory, pathKey, contentKey);
      final target = '$base/DocumentStates/$pathKey';
      tree['$base/DocumentStates'] = null;
      tree['$base/DocumentStates/path'] = null;
      tree[target] = jsonEncode(
        const PersistedDocumentState(pageName: 'Newer'),
      );
      expect((await state.fullSync()).isFullySuccessful, isFalse);
      expect(log, contains('PUT $target 412'));
      expect(jsonDecode(tree[target]!)['pageName'], 'Newer');
      expect((await state.operationsStream.first).single.path, '/$pathKey');
      expect((await stateSystem.getFile(pathKey))?.pageName, 'Latest');
      expect(
        jsonDecode(tree['$base/DocumentStates/$contentKey']!)['pageName'],
        'Latest',
      );
    },
  );

  for (final mismatch in ['another account', 'an unrelated upload']) {
    test('refuses to migrate a journal with $mismatch', () async {
      final root = await state.getDirectory();
      await _saveBeforeUpgrade(
        mismatch == 'another account'
            ? storage.copyWith(username: 'other')
            : storage,
        root,
        pathKey,
        mismatch == 'another account' ? contentKey : 'Documents/unrelated.bfly',
      );
      final journal = File('$root.sync.json');
      final bytes = await journal.readAsBytes();
      await expectLater(state.fullSync(), throwsA(isA<SyncQueueConflict>()));
      expect(
        await DocumentStateService(stateSystem).load(pathKey: pathKey),
        isNull,
      );
      expect(await journal.readAsBytes(), bytes);
      expect(log, isEmpty);
    });
  }
}

// Use a separate isolate so the upgraded client must reopen the on-disk queue.
Future<void> _saveBeforeUpgrade(
  DavRemoteStorage storage,
  String directory,
  String pathKey,
  String contentKey,
) => Isolate.run(() async {
  final old = DavRemoteDirectoryFileSystem(
    storage: storage,
    config: FileSystemConfig(
      storeName: 'documentstates',
      variant: 'documentstates',
      getDirectory: (_) async => directory,
      database: 'test',
      databaseVersion: 1,
    ),
  )..setOnlineStatus(false);
  await old.cacheContent('/Documents/Note.bfly', utf8.encode('other data'));
  await old.updateFile(
    pathKey,
    encodePersistedDocumentState(const PersistedDocumentState(pageName: 'Old')),
  );
  for (final key in [pathKey, contentKey]) {
    await old.updateFile(
      key,
      encodePersistedDocumentState(
        const PersistedDocumentState(pageName: 'Latest'),
      ),
    );
  }
  old.client.close();
});
