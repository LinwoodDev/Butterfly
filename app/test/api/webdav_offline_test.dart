import 'dart:io';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/editor_session.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart' show Mock;
import 'package:shared_preferences/shared_preferences.dart';

class _Context extends Fake implements BuildContext {}

class _OfflineClient extends Mock implements HttpClient {
  final requests = <String>[];

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    requests.add('$method ${url.path}');
    throw const SocketException('Unexpected offline request');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = DavRemoteStorage(
    name: 'test',
    username: 'test',
    url: 'https://offline.invalid',
    paths: {'documents': 'docs'},
    pinnedPaths: {
      'documents': ['/A', '/B'],
    },
  );
  late SettingsCubit settings;
  late ButterflyFileSystem files;

  DocumentFileSystem offlineDocuments() {
    final client = _OfflineClient();
    final documents = HttpOverrides.runZoned(
      () => files.buildDocumentSystem(settings.getRemote(storage.identifier)),
      createHttpClient: (_) => client,
    );
    documents.remoteSystem!.setOnlineStatus(false);
    addTearDown(() => expect(client.requests, isEmpty));
    addTearDown(documents.release);
    return documents;
  }

  setUp(() async {
    final temp = await Directory.systemTemp.createTemp('butterfly_webdav_');
    addTearDown(() => temp.delete(recursive: true));
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      'document_path': temp.path,
      'connections': [storage.toJson()],
      'delayed_autosave': false,
      'sync_mode': SyncMode.manual.name,
    });
    settings = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(settings.close);
    files = ButterflyFileSystem(_Context(), settings);
    addTearDown(files.dispose);
  });

  for (final autosave in [false, true]) {
    test('offline WebDAV saves a new note once (autosave: $autosave)', () async {
      final remote = offlineDocuments().remoteSystem!;
      final states = files.buildDocumentStateSystem(settings.getRemote('test'));
      states.remoteSystem!.setOnlineStatus(false);
      final transform = TransformCubit(1);
      final session = EditorSessionCubit(
        service: DocumentStateService(
          states,
          settingsProvider: () =>
              const DocumentStatePersistenceSettings(layers: false),
        ),
        transformCubit: transform,
        initialState: const PersistedDocumentState(),
      );
      addTearDown(session.close);
      session.updateLayer(currentCollection: 'private');
      transform.size(2);
      var warnings = 0;
      final controller = EditorController(
        settings,
        transform,
        const CameraViewport.unbaked(),
        editorSessionCubit: session,
        onSaveFailed: () => warnings++,
      );
      final window = WindowCubit(fullScreen: false);
      addTearDown(window.close);
      final note = DocumentDefaults.createDocument(
        name: 'New',
        page: const DocumentPage().mapLayer(
          'layer',
          (layer) => layer.copyWith(content: [ShapeElement(id: 'offline')]),
        ),
      );
      final bloc = DocumentBloc(
        files,
        controller,
        window,
        note,
        const AssetLocation(remote: 'test', path: ''),
      );
      addTearDown(bloc.close);
      controller.saveCubit.setSaveState(saved: SaveState.unsaved);
      final location = (await bloc.save(
        force: !autosave,
        isAutosave: autosave,
      ))!;
      expect(location.remote, storage.identifier);
      expect(location.path, endsWith('.bfly'));
      expect(controller.saveCubit.state.saved, SaveState.saved);
      final cached = File(await remote.getAbsolutePath(location.path));
      final first = NoteData.fromData(await cached.readAsBytes());
      expect(first.getFirstPage()!.content.single.id, 'offline');
      expect((await remote.operationsStream.first).single.createOnly, isTrue);

      expect(await bloc.save(name: 'Edited', force: true), location);
      expect(NoteData.fromData(await cached.readAsBytes()).name, 'Edited');
      final operation = (await remote.operationsStream.first).single;
      expect(operation.type, SyncOperationType.update);
      expect(operation.status, SyncOperationStatus.pending);
      expect(operation.path, location.path);
      expect(operation.createOnly, isTrue);
      expect(warnings, 0);
      final key = documentStatePathKey(location, remoteStorage: true);
      final view = await states.getFile(key);
      expect(view?.camera.zoom, 2);
      expect(view?.layers.currentCollection, isEmpty);
      final uploads = await states.remoteSystem!.operationsStream.first;
      expect(
        uploads.map((op) => op.path),
        unorderedEquals([
          '/$key',
          '/${documentStateContentKey(documentStateContentHash(await cached.readAsBytes()))}',
        ]),
      );
      expect(uploads.every((op) => op.createOnly), isTrue);
    });
  }

  test(
    'two offline editors keep separate readable notes on later saves',
    () async {
      const location = AssetLocation(remote: 'test', path: '/A/shared.bfly');
      final remote = offlineDocuments().remoteSystem!;
      final states = files.buildDocumentStateSystem(settings.getRemote('test'));
      states.remoteSystem!.setOnlineStatus(false);
      final original = DocumentDefaults.createDocument(name: 'Original')
          .exportAsBytes();
      await remote.cacheContent(location.path, original);
      final window = WindowCubit(fullScreen: false);
      addTearDown(window.close);
      DocumentBloc openEditor() {
        final transform = TransformCubit(1);
        final session = EditorSessionCubit(
          service: DocumentStateService(states),
          transformCubit: transform,
          pathKey: documentStatePathKey(location, remoteStorage: true),
          contentHash: documentStateContentHash(original),
          initialState: const PersistedDocumentState(),
        );
        addTearDown(session.close);
        final controller = EditorController(
          settings,
          transform,
          const CameraViewport.unbaked(),
          editorSessionCubit: session,
        );
        final bloc = DocumentBloc(
          files,
          controller,
          window,
          NoteData.fromData(original),
          location,
        );
        addTearDown(bloc.close);
        return bloc;
      }

      final first = openEditor(), second = openEditor();
      expect(await first.save(name: 'First', force: true), location);
      final copy = (await second.save(name: 'Second', force: true))!;
      expect(copy.path, isNot(location.path));
      expect(copy.parent, location.parent);
      expect(copy.remote, location.remote);
      expect(await second.save(name: 'Second edit', force: true), copy);
      expect(await first.save(name: 'First edit', force: true), location);

      Future<String?> readName(AssetLocation path) async {
        final file = File(await remote.getAbsolutePath(path.path));
        return NoteData.fromData(await file.readAsBytes()).name;
      }

      expect(await readName(location), 'First edit');
      expect(await readName(copy), 'Second edit');
      expect(
        (await remote.operationsStream.first).map(
          (op) => (op.path, op.createOnly),
        ),
        unorderedEquals([(location.path, false), (copy.path, true)]),
      );
    },
  );

  test('an open note saves its editor state at the new connection', () async {
    const source = AssetLocation(path: '/note.bfly');
    const target = AssetLocation(remote: 'test', path: '/note.bfly');
    final encrypted = storage.copyWith(
      extra: {connectionEncryptionEnabledKey: true},
    );
    await settings.resetSettings(
      (s, _) => s.copyWith(connections: [encrypted], autosave: false),
    );
    await connectionEncryptionPasswordStorage.write(encrypted, 'secret');
    addTearDown(() => connectionEncryptionPasswordStorage.delete(encrypted));
    final note = DocumentDefaults.createDocument(name: 'Note');
    final remote = offlineDocuments();
    final states = files.buildDocumentStateSystem(encrypted);
    states.remoteSystem!.setOnlineStatus(false);
    final transform = TransformCubit(1);
    final local = files.buildDocumentStateSystem();
    final session = EditorSessionCubit(
      service: DocumentStateService(local),
      transformCubit: transform,
      pathKey: documentStatePathKey(source),
      initialState: const PersistedDocumentState(),
    );
    addTearDown(session.close);
    final controller = EditorController(
      settings,
      transform,
      const CameraViewport.unbaked(),
      editorSessionCubit: session,
    );
    final window = WindowCubit(fullScreen: false);
    addTearDown(window.close);
    final bloc = DocumentBloc(files, controller, window, note, source);
    addTearDown(bloc.close);
    session.updateAreaNavigator(create: false);
    final documents = files.buildDocumentSystem();
    final edited = bloc.stream.first;
    bloc.add(const DocumentDescriptionChanged(name: 'Before move'));
    await edited;
    final saving = bloc.save(force: true);
    await controller.saveCubit.changePath(bloc, source, () async {
      final saved =
          await documents.getAsset(source.path) as FileSystemFile<NoteFile>;
      expect(saved.data!.load()!.name, 'Before move');
      final copy = await remote.createFile(target.path, saved.data!);
      await documents.deleteAsset(source.path);
      return (copy.location, copy.data);
    }, destination: encrypted);
    expect(await saving, source);
    final key = documentStatePathKey(target, remoteStorage: true);
    expect((await states.getFile(key))?.areaNavigator.create, isFalse);
    expect(await local.getKeys(), isEmpty);
    bloc.undo();
    expect((bloc.state as DocumentLoadSuccess).metadata.name, 'Note');
    session.updateAutoThumbnail(true);
    expect(await bloc.save(name: 'Edited', force: true), target);
    final cached = File(
      await remote.remoteSystem!.getAbsolutePath(target.path),
    );
    final bytes = await cached.readAsBytes();
    expect(NoteFile(bytes).isEncrypted(), isTrue);
    expect(NoteData.fromData(bytes, password: 'secret').name, 'Edited');
    bloc.redo();
    expect((bloc.state as DocumentLoadSuccess).metadata.name, 'Before move');
    expect(controller.saveCubit.isEncrypted(bloc.state), isTrue);
    final decrypted = bloc.stream.first;
    bloc.add(const EncryptionChanged(null));
    await decrypted;
    expect(await bloc.save(force: true), target);
    final plain = await cached.readAsBytes();
    expect(NoteFile(plain).isEncrypted(), isFalse);
    final contentKey = documentStateContentKey(documentStateContentHash(plain));
    expect((await states.getFile(contentKey))?.autoThumbnail, isTrue);
    expect((await states.getFile(key))?.autoThumbnail, isTrue);
    expect(await local.getKeys(), isEmpty);

    await controller.saveCubit.changePath(bloc, target, () async {
      final copy = await documents.createFile(source.path, NoteFile(plain));
      return (copy.location, null);
    }, duplicate: true);
    session.updateAutoThumbnail(false);
    await session.saveNow();
    expect(
      (await local.getFile(documentStatePathKey(source)))?.autoThumbnail,
      isFalse,
    );
    expect((await states.getFile(key))?.autoThumbnail, isTrue);
    expect((await states.getFile(contentKey))?.autoThumbnail, isTrue);
  });

  test('an open note rejects a different account reusing its name', () async {
    const source = AssetLocation(remote: 'test', path: '/note.bfly');
    final controller = EditorController(
      settings,
      TransformCubit(1),
      const CameraViewport.unbaked(),
    );
    final window = WindowCubit(fullScreen: false);
    addTearDown(window.close);
    final bloc = DocumentBloc(
      files,
      controller,
      window,
      DocumentDefaults.createDocument(),
      source,
    );
    addTearDown(bloc.close);
    controller.saveCubit.setSaveState(saved: SaveState.unsaved);
    await settings.resetSettings(
      (s, _) => s.copyWith(connections: [storage.copyWith(username: 'other')]),
    );
    final other = offlineDocuments().remoteSystem!;
    expect(await bloc.save(force: true), isNull);
    expect(controller.saveCubit.state.saved, SaveState.unsaved);
    expect(await other.operationsStream.first, isEmpty);
  });

  test(
    'offline WebDAV move survives rebuilding the client after repinning',
    () async {
      final documents = offlineDocuments();
      final before = documents.remoteSystem!;
      final note = DocumentDefaults.createDocument(name: 'Before');
      await before.cacheContent('/B/note.bfly', note.exportAsBytes());
      await Directory(await before.getAbsolutePath('/A')).create();
      await documents.moveAsset('/B', '/A/B');
      await settings.moveAssetReferences(
        const AssetLocation(remote: 'test', path: '/B'),
        const AssetLocation(remote: 'test', path: '/A/B'),
        directory: true,
      );
      final updated = settings.getRemote(storage.identifier) as RemoteStorage;
      expect(updated.pinnedPaths['documents'], ['/A', '/A/B']);
      final reopened = offlineDocuments();
      final after = reopened.remoteSystem!;
      expect(after, isNot(same(before)));
      final move = (await after.operationsStream.first).single;
      expect(move.type, SyncOperationType.move);
      expect(move.path, '/B');
      expect(move.destination, '/A/B');

      const location = AssetLocation(remote: 'test', path: '/A/B/note.bfly');
      final cached = File(await after.getAbsolutePath(location.path));
      expect(NoteData.fromData(await cached.readAsBytes()).name, 'Before');
      await reopened.saveFileStream(
        location,
        note.setName('Edited').exportAsStream(),
      );
      expect(NoteData.fromData(await cached.readAsBytes()).name, 'Edited');
      final queue = await after.operationsStream.first;
      expect(queue.map((op) => op.type), [
        SyncOperationType.move,
        SyncOperationType.update,
      ]);
      expect(queue.last.path, location.path);
    },
  );
}
