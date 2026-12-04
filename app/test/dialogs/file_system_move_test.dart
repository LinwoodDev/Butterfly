import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/dialogs/file_system/move.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/file_system.dart';
import '../helpers/mocks.dart';

class _MoveTestDocuments extends DocumentFileSystem {
  _MoveTestDocuments()
    : super.raw(
        MockFileSystem(),
        config: const MockFileSystemConfig(),
        onEncode: encodeNoteFile,
        onDecode: decodeNoteFile,
      );

  late String rootChild;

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

class _MoveTestFileSystem extends MockButterflyFileSystem {
  final documents = _MoveTestDocuments();

  @override
  DocumentFileSystem buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => documents;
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
                  fileSystem: fileSystem.buildDocumentSystem(),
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
