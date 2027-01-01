import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/editor_session.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/services/sync.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Context extends Fake implements BuildContext {}

class _Loopback extends HttpOverrides {}

class _Connectivity extends ConnectivityPlatform {
  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const first = DavRemoteStorage(
    name: 'Cloud',
    username: 'alice',
    url: 'https://dav.invalid',
    paths: {'': 'Notes', 'documents': 'Docs'},
    extra: {connectionEncryptionEnabledKey: true},
  );
  final second = first.copyWith(username: 'bob');
  const note = AssetLocation(remote: 'Cloud', path: '/note.bfly');
  late SettingsCubit settings;
  late ButterflyFileSystem files;

  RemoteFileSystem documents(RemoteStorage storage) {
    final remote = files.buildDocumentSystem(storage).remoteSystem!;
    remote.setOnlineStatus(false);
    addTearDown(() => remote.client.close(force: true));
    return remote;
  }

  setUp(() async {
    final temp = await Directory.systemTemp.createTemp('connection-switch-');
    addTearDown(() => temp.delete(recursive: true));
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      'document_path': temp.path,
      'sync_mode': SyncMode.manual.name,
    });
    settings = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settings.close);
    files = ButterflyFileSystem(_Context(), settings);
    addTearDown(files.dispose);
    await settings.addRemote(first, password: 'first login');
  });

  test('only saved connections inherit their two legacy credentials', () async {
    final login = 'remote ${first.encodeIdentifier()}';
    final key = 'connection-encryption ${first.encodeIdentifier()}';
    FlutterSecureStorage.setMockInitialValues({
      login: 'old login',
      key: 'old key',
    });
    expect(await passwordStorage.read(second), isNull);
    await loadConnectionPasswords(settings.state.connections);
    expect(await passwordStorage.read(first), 'old login');
    expect(readConnectionEncryptionPassword(first), 'old key');
    expect(await passwordStorage.read(second), isNull);
    expect(readConnectionEncryptionPassword(second), isNull);
    const secure = FlutterSecureStorage();
    expect(await secure.read(key: login), isNull);
    expect(await secure.read(key: key), isNull);
    await passwordStorage.write(first, 'reauthenticated');
    await loadConnectionPasswords(settings.state.connections);
    expect(await passwordStorage.read(first), 'reauthenticated');
  });

  test(
    'removing a connection revokes both passwords and its recent files',
    () async {
      const local = AssetLocation(path: '/note.bfly');
      await settings.addRecentHistory(local);
      await settings.addRecentHistory(note);
      await connectionEncryptionPasswordStorage.write(first, 'first key');
      expect(await passwordStorage.read(first), 'first login');
      await settings.deleteRemote(first.identifier);
      expect(await passwordStorage.read(first), isNull);
      expect(readConnectionEncryptionPassword(first), isNull);
      await settings.addRemote(second, password: 'second login');
      await connectionEncryptionPasswordStorage.write(second, 'second key');
      expect(await passwordStorage.read(first), isNull);
      expect(readConnectionEncryptionPassword(first), isNull);
      expect(await passwordStorage.read(second), 'second login');
      expect(readConnectionEncryptionPassword(second), 'second key');
      final saved = ButterflySettings.fromPrefs(
        await SharedPreferences.getInstance(),
      );
      expect(saved.history, [local]);
    },
  );

  test(
    'live clients keep account, host and target directories separate',
    () async {
      final old = documents(first);
      await old.cacheContent(note.path, utf8.encode('private'));
      for (final storage in [
        second,
        first.copyWith(url: 'https://other.invalid'),
        first.copyWith.paths.put('', 'Other'),
        first.copyWith.paths.put('documents', 'Other'),
      ]) {
        final current = documents(storage);
        expect(await current.getCachedContent(note.path), isNull);
        expect(
          await current.getAbsolutePath(note.path),
          isNot(await old.getAbsolutePath(note.path)),
        );
      }
    },
  );

  test('a reused name does not expose a clean offline copy', () async {
    final old = documents(first);
    await old.cacheContent(note.path, utf8.encode('private'));
    expect(await old.operationsStream.first, isEmpty);
    await settings.deleteRemote(first.identifier);
    await settings.addRemote(second, password: 'second login');
    final current = documents(second);
    expect(await current.getCachedContent(note.path), isNull);
    await current.cacheContent(note.path, utf8.encode('new'));
    expect(
      await File(await old.getAbsolutePath(note.path)).readAsString(),
      'private',
    );
  });

  for (final shared in [false, true]) {
    test(
      'moving a note with identical keys (shared state directory: $shared)',
      () async {
        final source = files.buildDocumentStateSystem(first);
        final target = files.buildDocumentStateSystem(
          (shared ? first : second).copyWith(
            name: 'Other',
            paths: {...first.paths, 'documents': 'OtherDocs'},
          ),
        );
        for (final fs in [source, target]) {
          fs.remoteSystem!.setOnlineStatus(false);
          addTearDown(() => fs.remoteSystem!.client.close(force: true));
        }
        final path = documentStatePathKey(note, remoteStorage: true);
        final hash = documentStateContentHash(utf8.encode('same bytes'));
        final content = documentStateContentKey(hash);
        final transform = TransformCubit(1);
        addTearDown(transform.close);
        final session = EditorSessionCubit(
          service: DocumentStateService(source),
          transformCubit: transform,
          pathKey: path,
          contentHash: hash,
          initialState: const PersistedDocumentState(),
        );
        addTearDown(session.close);
        session.updateAutoThumbnail(true);
        await session.saveNow();
        expect((await source.getFile(path))?.autoThumbnail, isTrue);
        session.changeLocation(
          pathKey: path,
          destination: DocumentStateService(target),
        );
        await session.saveNow();
        for (final key in [path, content]) {
          expect(
            await source.remoteSystem!.getCachedContent(key),
            shared ? isNotNull : isNull,
          );
          expect((await target.getFile(key))?.autoThumbnail, isTrue);
        }
        final old = await source.remoteSystem!.operationsStream.first;
        expect(
          old.where((op) => op.type == SyncOperationType.delete),
          shared ? isEmpty : hasLength(2),
        );
        expect(
          (await target.remoteSystem!.operationsStream.first).map(
            (op) => op.type,
          ),
          [SyncOperationType.update, SyncOperationType.update],
        );
      },
    );
  }

  test(
    'an open client follows its pending uploads to the new data folder',
    () async {
      final old = documents(first);
      final root = await getButterflyDirectory();
      await old.updateFile(note.path, utf8.encode('before'));
      final target = await Directory('$root/moved').create();
      await Directory('$root/Remotes').rename('${target.path}/Remotes');
      await settings.changeDocumentPath(target.path);
      await old.updateFile('/second.bfly', utf8.encode('after'));

      final reopened = files.buildDocumentSystem(first, true).remoteSystem!;
      addTearDown(() => reopened.client.close(force: true));
      expect(await Directory('$root/Remotes').exists(), isFalse);
      expect((await reopened.operationsStream.first).map((op) => op.path), [
        note.path,
        '/second.bfly',
      ]);
      expect(
        await File(await reopened.getAbsolutePath('/second.bfly'))
            .readAsString(),
        'after',
      );
    },
  );

  test(
    'each server receives only its own pending bytes and credentials',
    () async {
      final uploads = <(String, String?, String)>[];
      final started = Completer<void>();
      final finish = Completer<void>();
      Future<String> serve(String name) async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) async {
          expect(request.method, 'PUT');
          final body = await utf8.decoder.bind(request).join();
          if (body == 'running') {
            expect(request.uri.path, '/Notes/Docs/running.bfly');
            started.complete();
            await finish.future;
          } else {
            expect(request.uri.path, '/Notes/Docs/note.bfly');
          }
          uploads.add((
            name,
            request.headers.value(HttpHeaders.authorizationHeader),
            body,
          ));
          request.response.statusCode = HttpStatus.created;
          await request.response.close();
        });
        return 'http://127.0.0.1:${server.port}';
      }

      Future<RemoteFileSystem> connect(
        RemoteStorage storage,
        String password,
      ) async {
        await settings.addRemote(storage, password: password);
        return HttpOverrides.runWithHttpOverrides(
          () => documents(storage),
          _Loopback(),
        );
      }

      String basic(String value) => 'Basic ${base64Encode(utf8.encode(value))}';
      await settings.deleteRemote(first.identifier);
      final alice = first.copyWith(url: await serve('A'));
      final bob = second.copyWith(url: await serve('B'));
      final old = await connect(alice, 'first login');
      await old.updateFile('/running.bfly', utf8.encode('running'));
      await old.updateFile(note.path, utf8.encode('first'));
      final original = ConnectivityPlatform.instance;
      ConnectivityPlatform.instance = _Connectivity();
      addTearDown(() => ConnectivityPlatform.instance = original);
      final service = SyncService(_Context(), files);
      addTearDown(service.dispose);
      await started.future;
      final syncing = old.fullSync();
      await settings.deleteRemote(alice.identifier);
      finish.complete();
      await syncing;
      service.dispose();
      expect(uploads, [('A', basic('alice:first login'), 'running')]);
      uploads.clear();
      final current = await connect(bob, 'second login');
      await current.updateFile(note.path, utf8.encode('second'));
      current.setOnlineStatus(true);
      expect((await current.fullSync()).isFullySuccessful, isTrue);
      expect(uploads, [('B', basic('bob:second login'), 'second')]);
      expect((await old.operationsStream.first).single.path, note.path);
      await settings.deleteRemote(bob.identifier);
      final restored = await connect(alice, 'new login');
      restored.setOnlineStatus(true);
      expect((await restored.fullSync()).isFullySuccessful, isTrue);
      expect(uploads, [
        ('B', basic('bob:second login'), 'second'),
        ('A', basic('alice:new login'), 'first'),
      ]);
      expect(await restored.operationsStream.first, isEmpty);
    },
  );
}
