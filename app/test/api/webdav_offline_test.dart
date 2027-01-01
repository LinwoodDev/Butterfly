import 'dart:io';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/models/viewport.dart';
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
    test(
      'offline WebDAV saves a new note once (autosave: $autosave)',
      () async {
        final remote = offlineDocuments().remoteSystem!;
        final controller = EditorController(
          settings,
          TransformCubit(1),
          const CameraViewport.unbaked(),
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
      },
    );
  }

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
