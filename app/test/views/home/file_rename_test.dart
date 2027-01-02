import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/views/files/entity.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../helpers/file_system.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockButterflyFileSystem fileSystem;
  late MockSettingsCubit settingsCubit;

  setUpAll(() => registerFallbackValue(AssetLocation.empty));

  setUp(() {
    fileSystem = MockButterflyFileSystem();
    settingsCubit = configureFileSystemSettings(fileSystem);
  });

  Future<void> startRenaming(
    WidgetTester tester,
    FileSystemEntity<NoteFile> entity, {
    DocumentBloc? editor,
    bool grid = false,
    VoidCallback? onTap,
  }) async {
    await tester.pumpWidget(
      buildFileSystemTestApp(
        fileSystem: fileSystem,
        child: RepositoryProvider<DocumentBloc?>.value(
          value: editor,
          child: Center(
            child: FileEntityItem(
              entity: entity,
              gridView: grid,
              isMobile: false,
              onTap: onTap ?? () {},
              onReload: () => fail('Renaming must not reload the file view'),
              onChanged: (_) {},
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await startFileRename(tester, find.byType(FileEntityItem));
  }

  String renameText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> saveRename(
    WidgetTester tester, {
    bool viaKeyboard = false,
  }) async {
    if (viaKeyboard) {
      await tester.testTextInput.receiveAction(TextInputAction.done);
    } else {
      await tester.tap(find.byTooltip('Save'));
    }
    await tester.pumpAndSettle();
  }

  DocumentBloc openDocument(NoteData data, AssetLocation location) {
    when(() => settingsCubit.addRecentHistory(any())).thenAnswer((_) async {});
    final controller = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(),
    );
    final window = WindowCubit(fullScreen: false);
    final bloc = DocumentBloc(fileSystem, controller, window, data, location);
    addTearDown(window.close);
    addTearDown(controller.close);
    addTearDown(bloc.close);
    return bloc;
  }

  for (final crossStorage in [false, true]) {
    testWidgets(
      'drop ${crossStorage ? "rejects a note from another connection" : "redirects saves for the open note"}',
      (tester) async {
        final system = fileSystem.buildDocumentSystem();
        final data = DocumentDefaults.createDocument(name: 'Original');
        final note = await system.createFile('/Original.bfly', data.toFile());
        final folder = await system.createDirectory('/notes');
        final bloc = openDocument(data, note.location);
        final source = crossStorage
            ? FileSystemFile<NoteFile>(note.location.copyWith(remote: 'Other'))
            : note;
        await tester.pumpWidget(
          buildFileSystemTestApp(
            fileSystem: fileSystem,
            child: RepositoryProvider<DocumentBloc>.value(
              value: bloc,
              child: Column(
                children: [
                  for (final asset in [source, folder])
                    FileEntityItem(
                      entity: asset,
                      isMobile: false,
                      onTap: () {},
                      onReload: () {},
                      onChanged: (_) {},
                      onSelected: (_) {},
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final items = find.byType(FileEntityItem);
        final gesture = await tester.startGesture(
          tester.getCenter(items.first),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(const Duration(seconds: 1));
        await gesture.moveTo(tester.getCenter(items.last));
        await tester.pump();
        await gesture.up();
        await tester.pumpAndSettle();
        final path = crossStorage ? note.path : '/notes/Original.bfly';
        expect(bloc.editorController.saveCubit.state.location.path, path);
        expect(await system.hasAsset(note.path), crossStorage);
        expect(await system.hasAsset('/notes/Original.bfly'), !crossStorage);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );
  }

  for (final directory in [false, true]) {
    testWidgets(
      'renaming the open ${directory ? "folder" : "note"} redirects subsequent saves',
      (tester) async {
        final system = fileSystem.buildDocumentSystem();
        final data = DocumentDefaults.createDocument(name: 'Original');
        final note = await system.createFile(
          '/notes/Original.bfly',
          data.toFile(),
        );
        final source = directory ? (await system.getAsset('/notes'))! : note;
        final bloc = openDocument(data, note.location);
        await startRenaming(tester, source, editor: bloc);
        await tester.enterText(find.byType(TextField), 'Renamed');
        await saveRename(tester);
        final path = directory
            ? '/Renamed/Original.bfly'
            : '/notes/Renamed.bfly';
        expect(bloc.editorController.saveCubit.state.location.path, path);
        await tester.runAsync(
          () => bloc.save(name: 'After rename', force: true),
        );
        expect(await system.hasAsset(note.path), isFalse);
        final moved = await system.getAsset(path) as FileSystemFile<NoteFile>;
        expect(moved.data!.load()!.name, 'After rename');
      },
    );
  }

  testWidgets('renaming a disconnected entry leaves its local namesake alone', (
    tester,
  ) async {
    final system = fileSystem.buildDocumentSystem();
    final local = await createTestNote(system, '/notes/original.bfly');
    final stale = FileSystemFile<NoteFile>(
      local.location.copyWith(remote: 'Removed'),
    );
    await startRenaming(tester, stale);
    await tester.enterText(find.byType(TextField), 'Renamed');
    await saveRename(tester);
    expect(await system.hasAsset(local.path), isTrue);
    expect(await system.hasAsset('/notes/Renamed.bfly'), isFalse);
  });

  testWidgets('opening a note discards an unfinished rename', (tester) async {
    final system = fileSystem.buildDocumentSystem();
    final entity = await createTestNote(system, '/notes/original.bfly');
    await startRenaming(
      tester,
      entity,
      onTap: () => Navigator.of(tester.element(find.byType(FileEntityItem)))
          .push<void>(
            MaterialPageRoute(
              builder: (_) =>
                  Scaffold(appBar: AppBar(title: const Text('Opened note'))),
            ),
          ),
    );
    await tester.enterText(find.byType(TextField), 'Unsubmitted edit');
    await tester.tap(
      find
          .descendant(
            of: find.byType(FileEntityItem),
            matching: find.byType(PhosphorIcon),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Opened note'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(await system.getAsset(entity.path), isA<FileSystemFile<NoteFile>>());
    expect(await system.getAsset('/notes/Unsubmitted edit.bfly'), isNull);
    await startFileRename(tester, find.byType(FileEntityItem));
    expect(renameText(tester), 'original');
  });

  for (final (grid, viaKeyboard, extension, name) in [
    (false, true, 'bfly', 'Important note.bfly'),
    (false, false, 'tbfly', 'Important note'),
    (true, false, 'bfly', 'Important note'),
    (true, true, 'tbfly', 'Important note.bfly'),
  ]) {
    testWidgets(
      '${grid ? 'grid' : 'list'} renames "$name" via ${viaKeyboard ? 'keyboard' : 'button'} with fixed .$extension',
      (tester) async {
        final system = fileSystem.buildDocumentSystem();
        final entity = await createTestNote(
          system,
          '/notes/original.$extension',
        );
        await startRenaming(tester, entity, grid: grid);
        expect(renameText(tester), 'original');
        await tester.enterText(find.byType(TextField), name);
        await saveRename(tester, viaKeyboard: viaKeyboard);

        final targetPath = '/notes/$name.$extension';
        final renamed =
            await system.getAsset(targetPath) as FileSystemFile<NoteFile>;
        expect(renamed.data?.data, [1, 2, 3]);
        expect(await system.getAsset(entity.path), isNull);
        verify(
          () => settingsCubit.moveAssetReferences(
            entity.location,
            AssetLocation(path: targetPath),
            directory: false,
          ),
        ).called(1);
      },
    );
  }

  for (final grid in [false, true]) {
    testWidgets('${grid ? 'grid' : 'list'} keeps dots in folder names', (
      tester,
    ) async {
      final system = fileSystem.buildDocumentSystem();
      final entity = await system.createDirectory('/notes/folder.bfly');
      await createTestNote(system, '/notes/folder.bfly/Child.bfly');
      await startRenaming(tester, entity, grid: grid);
      expect(renameText(tester), 'folder.bfly');
      await tester.enterText(find.byType(TextField), 'Renamed.folder');
      await saveRename(tester);
      expect(
        await system.getAsset('/notes/Renamed.folder'),
        isA<FileSystemDirectory<NoteFile>>(),
      );
      expect(
        await system.getAsset('/notes/Renamed.folder/Child.bfly'),
        isA<FileSystemFile<NoteFile>>(),
      );
      verify(
        () => settingsCubit.moveAssetReferences(
          entity.location,
          const AssetLocation(path: '/notes/Renamed.folder'),
          directory: true,
        ),
      ).called(1);
    });
  }

  testWidgets('an empty rename keeps a valid text-note extension', (
    tester,
  ) async {
    final system = fileSystem.buildDocumentSystem();
    final entity = await createTestNote(system, '/notes/original.tbfly');
    await startRenaming(tester, entity);
    await tester.enterText(find.byType(TextField), '');
    await saveRename(tester);
    final referencesMoved = verify(
      () => settingsCubit.moveAssetReferences(
        entity.location,
        captureAny(),
        directory: false,
      ),
    );
    final renamed = referencesMoved.captured.single as AssetLocation;
    expect(renamed.fileType, AssetFileType.textNote);
    expect(renamed.fileNameWithoutExtension, isNotEmpty);
    final moved =
        await system.getAsset(renamed.path) as FileSystemFile<NoteFile>;
    expect(moved.data?.data, [1, 2, 3]);
    expect(await system.getAsset(entity.path), isNull);
  });

  testWidgets('an unchanged name ending in .bfly keeps the complete filename', (
    tester,
  ) async {
    final system = fileSystem.buildDocumentSystem();
    final entity = await createTestNote(system, '/notes/original.bfly.bfly');
    await startRenaming(tester, entity);
    expect(renameText(tester), 'original.bfly');
    await saveRename(tester);
    expect(await system.getAsset(entity.path), isA<FileSystemFile<NoteFile>>());
    expect(await system.getAsset('/notes/original.bfly'), isNull);
    verifyNever(
      () => settingsCubit.moveAssetReferences(
        any(),
        any(),
        directory: any(named: 'directory'),
      ),
    );
  });
}
