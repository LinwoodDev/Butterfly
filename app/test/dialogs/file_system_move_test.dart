import 'dart:async';
import 'dart:typed_data';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/dialogs/file_system/move.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/file_system.dart';
import '../helpers/mocks.dart';

class _Remote extends Mock implements RemoteFileSystem {}

class _MoveTestDocuments extends DocumentFileSystem {
  _MoveTestDocuments([DirectoryFileSystem? backend])
    : super.raw(
        backend ?? MockFileSystem(),
        config: const MockFileSystemConfig(),
        onEncode: encodeNoteFile,
        onDecode: decodeNoteFile,
      );

  late String rootChild;
  @override
  RemoteFileSystem? remoteSystem;

  @override
  Future<FileSystemEntity<NoteFile>?> readAsset(
    String path, {
    bool readData = true,
    bool forceRemote = false,
  }) async {
    if (path == '/') {
      return FileSystemDirectory(
        const AssetLocation(path: '/'),
        assets: [FileSystemDirectory(AssetLocation(path: rootChild))],
      );
    }
    return super.readAsset(path, readData: readData, forceRemote: forceRemote);
  }
}

class _CloudStorage extends MockFileSystem {
  late final upload = Completer<void>();
  final server = MockFileSystem();
  bool offline = false;
  String? failReadAt;

  @override
  Future<RawFileSystemEntity?> readAsset(
    String path, {
    bool readData = true,
    bool forceRemote = false,
  }) async {
    if (!forceRemote) {
      final cached = await super.readAsset(path, readData: readData);
      if (cached != null || !offline) return cached;
    }
    if (offline || path == failReadAt) throw const NetworkException('Offline');
    return server.readAsset(path, readData: readData);
  }

  @override
  Future<void> updateFile(
    String path,
    Uint8List data, {
    bool forceSync = false,
  }) async {
    if (forceSync) await upload.future;
    await super.updateFile(path, data);
  }
}

class _MoveTestFileSystem extends MockButterflyFileSystem {
  final documents = _MoveTestDocuments();
  final cloud = _CloudStorage();
  late final remoteDocuments = _MoveTestDocuments(cloud)
    ..rootChild = '/cloudFolder';

  @override
  DocumentFileSystem buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => storage == null ? documents : remoteDocuments;
}

void main() {
  setUpAll(() => registerFallbackValue(AssetLocation.empty));

  late _MoveTestFileSystem fileSystem;
  late List<AssetLocation>? result;

  setUp(() {
    fileSystem = _MoveTestFileSystem();
    configureFileSystemSettings(fileSystem);
    result = null;
  });

  Future<void> openMoveDialog(
    WidgetTester tester,
    List<AssetLocation> assets,
  ) async {
    await tester.pumpWidget(
      buildFileSystemTestApp(
        fileSystem: fileSystem,
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showDialog<List<AssetLocation>>(
                context: context,
                builder: (_) => FileSystemAssetMoveDialog(
                  assets: assets,
                  fileSystem: fileSystem.buildDocumentSystem(
                    fileSystem.settingsCubit.getRemote(assets.first.remote),
                  ),
                ),
              );
            },
            child: const Text('Open move dialog'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open move dialog'));
    await tester.pumpAndSettle();
  }

  Future<void> moveToCloud(WidgetTester tester) async {
    const remote = DavRemoteStorage(
      name: 'Cloud',
      username: 'test',
      url: 'https://example.org',
    );
    final settings = configureFileSystemSettings(fileSystem);
    final state = settings.state.copyWith(connections: [remote]);
    when(() => settings.state).thenReturn(state);
    when(() => settings.getRemote(remote.identifier)).thenReturn(remote);
    fileSystem.cloud.addFile('/cloudFolder/other.bfly', Uint8List(0));
    final system = fileSystem.documents..rootChild = '/parent';
    final note = await createTestNote(system, '/parent/note.bfly');
    await openMoveDialog(tester, [note.location]);
    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cloud').last);
    await tester.pumpAndSettle();
    expect(find.text('cloudFolder'), findsOneWidget);
    await tester.tap(find.text('Move'));
    await tester.pump();
  }

  Future<void> moveFromCloud(
    WidgetTester tester,
    String path, {
    List<SyncOperation> pending = const [],
    VoidCallback? beforeMove,
  }) async {
    const remote = DavRemoteStorage(
      name: 'Cloud',
      username: 'test',
      url: 'https://example.org',
    );
    final settings = configureFileSystemSettings(fileSystem);
    final state = settings.state.copyWith(connections: [remote]);
    when(() => settings.state).thenReturn(state);
    when(() => settings.getRemote(remote.identifier)).thenReturn(remote);
    final queue = _Remote();
    when(() => queue.operationsStream).thenAnswer((_) => Stream.value(pending));
    fileSystem.remoteDocuments.remoteSystem = queue;
    fileSystem.documents.rootChild = '/local';
    fileSystem.cloud.addFile('/course/note.bfly', Uint8List.fromList([1]));
    await openMoveDialog(tester, [AssetLocation(path: path, remote: 'Cloud')]);
    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Local').last);
    await tester.pumpAndSettle();
    beforeMove?.call();
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();
  }

  testWidgets('replacing the source before a move preserves both accounts', (
    tester,
  ) async {
    fileSystem.cloud.server.addFile(
      '/course/note.bfly',
      Uint8List.fromList([2]),
    );
    await moveFromCloud(
      tester,
      '/course/note.bfly',
      beforeMove: () {
        final settings = fileSystem.settingsCubit;
        final source = settings.getRemote('Cloud')! as DavRemoteStorage;
        when(() => settings.getRemote('Cloud'))
            .thenReturn(source.copyWith(username: 'replacement'));
      },
    );
    expect(result, isNull);
    expect(await fileSystem.cloud.hasAsset('/course/note.bfly'), isTrue);
    expect(await fileSystem.documents.hasAsset('/note.bfly'), isFalse);
    expect(find.textContaining('changed during transfer'), findsOneWidget);
  });

  testWidgets('an unavailable uncached source shows its read error', (
    tester,
  ) async {
    fileSystem.cloud.offline = true;
    await moveFromCloud(tester, '/uncached.bfly');
    expect(find.textContaining('Offline'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('offline folder move cannot delete a partially cached source', (
    tester,
  ) async {
    fileSystem.cloud.offline = true;
    await moveFromCloud(tester, '/course');
    expect(find.textContaining('Offline'), findsOneWidget);
    expect(await fileSystem.cloud.hasAsset('/course/note.bfly'), isTrue);
    expect(await fileSystem.documents.hasAsset('/course'), isFalse);
    expect(result, isNull);
  });

  testWidgets('a failed child download leaves the source directory intact', (
    tester,
  ) async {
    fileSystem.cloud.server.addFile(
      '/course/note.bfly',
      Uint8List.fromList([2]),
    );
    fileSystem.cloud.failReadAt = '/course/note.bfly';
    await moveFromCloud(tester, '/course');
    expect(find.textContaining('Offline'), findsOneWidget);
    expect(await fileSystem.cloud.hasAsset('/course/note.bfly'), isTrue);
    expect(result, isNull);
  });

  testWidgets('a second connection cannot move a folder inside itself', (
    tester,
  ) async {
    const source = DavRemoteStorage(
      name: 'Cloud',
      username: 'test',
      url: 'https://example.org',
      paths: {'documents': 'notes'},
    );
    final target = source.copyWith(
      name: 'Nested',
      paths: {'documents': 'notes/course/archive'},
    );
    final settings = configureFileSystemSettings(fileSystem);
    final state = settings.state.copyWith(connections: [source, target]);
    when(() => settings.state).thenReturn(state);
    when(() => settings.getRemote(source.identifier)).thenReturn(source);
    when(() => settings.getRemote(target.identifier)).thenReturn(target);
    fileSystem.cloud.addFile('/course/note.bfly', Uint8List.fromList([1]));
    await openMoveDialog(tester, [
      const AssetLocation(path: '/course', remote: 'Cloud'),
    ]);
    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nested').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Cannot copy a directory into itself'),
      findsOneWidget,
    );
    expect(await fileSystem.cloud.hasAsset('/course/note.bfly'), isTrue);
    expect(result, isNull);
  });

  testWidgets(
    'a single remote note uses the server version despite a stale cache',
    (tester) async {
      fileSystem.cloud.server.addFile(
        '/course/note.bfly',
        Uint8List.fromList([2]),
      );
      await moveFromCloud(
        tester,
        '/course/note.bfly',
        pending: [SyncOperation(.update, '/other/note.bfly')],
      );
      expect(result?.single.path, '/note.bfly');
      expect(await fileSystem.documents.loadAbsolute('/note.bfly'), [2]);
      expect(await fileSystem.cloud.hasAsset('/course/note.bfly'), isFalse);
    },
  );

  testWidgets('moving a remote folder reads all current server versions', (
    tester,
  ) async {
    fileSystem.cloud.server
      ..addFile('/course/note.bfly', Uint8List.fromList([2]))
      ..addFile('/course/nested/other.bfly', Uint8List.fromList([3]));
    await moveFromCloud(tester, '/course');
    expect(result?.single.path, '/course');
    expect(await fileSystem.documents.loadAbsolute('/course/note.bfly'), [2]);
    expect(
      await fileSystem.documents.loadAbsolute('/course/nested/other.bfly'),
      [3],
    );
    expect(await fileSystem.cloud.hasAsset('/course'), isFalse);
  });

  for (final path in ['/course', '/course/note.bfly']) {
    testWidgets('pending upload prevents moving $path', (tester) async {
      fileSystem.cloud.server.addFile(
        '/course/note.bfly',
        Uint8List.fromList([2]),
      );
      await moveFromCloud(
        tester,
        path,
        pending: [SyncOperation(.update, '/course/note.bfly')],
      );
      expect(find.textContaining('Sync pending changes'), findsOneWidget);
      expect(await fileSystem.cloud.loadAbsolute('/course/note.bfly'), [1]);
      expect(result, isNull);
    });
  }

  testWidgets('a rejected upload keeps the original and reports the error', (
    tester,
  ) async {
    await moveToCloud(tester);
    fileSystem.cloud.upload.completeError(
      const NetworkException('Upload rejected'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Upload rejected'), findsOneWidget);
    expect(await fileSystem.documents.hasAsset('/parent/note.bfly'), isTrue);
    expect(result, isNull);
  });

  testWidgets('replacing the target during upload preserves the source', (
    tester,
  ) async {
    await moveToCloud(tester);
    final settings = fileSystem.settingsCubit;
    final target = settings.getRemote('Cloud')! as DavRemoteStorage;
    when(() => settings.getRemote('Cloud'))
        .thenReturn(target.copyWith(username: 'replacement'));
    fileSystem.cloud.upload.complete();
    await tester.pumpAndSettle();
    expect(await fileSystem.documents.hasAsset('/parent/note.bfly'), isTrue);
    expect(await fileSystem.cloud.loadAbsolute('/note.bfly'), [1, 2, 3]);
    expect(result, isNull);
    expect(find.textContaining('changed during transfer'), findsOneWidget);
  });

  testWidgets(
    'moving to cloud waits for the upload before deleting the local file',
    (tester) async {
      await moveToCloud(tester);
      expect(await fileSystem.documents.hasAsset('/parent/note.bfly'), isTrue);
      expect(result, isNull);
      fileSystem.cloud.upload.complete();
      await tester.pumpAndSettle();
      expect(await fileSystem.documents.hasAsset('/parent/note.bfly'), isFalse);
      expect(result?.single.remote, 'Cloud');
      expect(result?.single.path, '/note.bfly');
      expect(await fileSystem.cloud.loadAbsolute('/note.bfly'), [1, 2, 3]);
    },
  );

  testWidgets('moving to cloud preserves an existing destination file', (
    tester,
  ) async {
    fileSystem.cloud.addFile('/note.bfly', Uint8List.fromList([4]));
    await moveToCloud(tester);
    fileSystem.cloud.upload.complete();
    await tester.pumpAndSettle();
    expect(result?.single.path, '/note (1).bfly');
    expect(await fileSystem.cloud.loadAbsolute('/note.bfly'), [4]);
    expect(await fileSystem.cloud.loadAbsolute('/note (1).bfly'), [1, 2, 3]);
  });

  testWidgets('one tap selects the root for a folder move', (tester) async {
    final system = fileSystem.documents..rootChild = '/parent';
    final folder = await system.createDirectory('/parent/folder');
    await createTestNote(system, '/parent/folder/child.bfly');
    await openMoveDialog(tester, [folder.location]);

    final root = find.widgetWithText(ListTile, '/');
    final parent = find.widgetWithText(ListTile, 'parent');
    expect(tester.widget<ListTile>(root).selected, isFalse);
    expect(tester.widget<ListTile>(parent).selected, isTrue);
    await tester.tap(find.text('/'));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(root).selected, isTrue);
    expect(tester.widget<ListTile>(parent).selected, isFalse);
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();

    expect(await system.getAsset(folder.path), isNull);
    expect(result?.single.path, '/folder');
    expect(await system.getAsset('/folder/child.bfly'), isA<FileSystemFile>());
  });

  for (final name in ['folder', 'folder.with.dot']) {
    testWidgets('moving "$name" to an ancestor keeps its name', (tester) async {
      final system = fileSystem.documents..rootChild = '/ancestor';
      final folder = await system.createDirectory('/ancestor/parent/$name');
      await createTestNote(system, '${folder.path}/child.bfly');
      await openMoveDialog(tester, [folder.location]);

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        name,
      );
      await tester.tap(find.text('ancestor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move'));
      await tester.pumpAndSettle();

      expect(result?.single.path, '/ancestor/$name');
      expect(await system.getAsset(folder.path), isNull);
      expect(
        await system.getAsset('/ancestor/$name/child.bfly'),
        isA<FileSystemFile>(),
      );
    });
  }

  testWidgets('a batch move preserves folder and document names', (
    tester,
  ) async {
    final system = fileSystem.documents..rootChild = '/parent';
    final folder = await system.createDirectory('/parent/folder');
    await createTestNote(system, '${folder.path}/child.bfly');
    final note = await createTestNote(system, '/parent/note.tbfly');
    await openMoveDialog(tester, [folder.location, note.location]);

    await tester.tap(find.text('/'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();

    expect(result?.map((location) => location.path), [
      '/folder',
      '/note.tbfly',
    ]);
    expect(await system.getAsset('/folder/child.bfly'), isA<FileSystemFile>());
    expect(await system.getAsset('/note.tbfly'), isA<FileSystemFile>());
  });

  testWidgets('renaming a document during a move keeps its extension', (
    tester,
  ) async {
    final system = fileSystem.documents..rootChild = '/parent';
    final note = await createTestNote(system, '/parent/note.tbfly');
    await openMoveDialog(tester, [note.location]);

    await tester.enterText(find.byType(TextField), 'Renamed');
    await tester.tap(find.text('/'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();

    expect(result?.single.path, '/Renamed.tbfly');
    expect(await system.getAsset('/Renamed.tbfly'), isA<FileSystemFile>());
  });

  testWidgets('duplicating a folder in place creates a separate copy', (
    tester,
  ) async {
    final system = fileSystem.documents..rootChild = '/parent';
    final folder = await system.createDirectory('/parent/folder');
    await createTestNote(system, '${folder.path}/child.bfly');
    await openMoveDialog(tester, [folder.location]);

    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();

    expect(result?.single.path, '/parent/folder (1)');
    expect(
      await system.getAsset('/parent/folder (1)/child.bfly'),
      isA<FileSystemFile>(),
    );
    expect(
      await system.getAsset('/parent/folder/child.bfly'),
      isA<FileSystemFile>(),
    );
  });
}
