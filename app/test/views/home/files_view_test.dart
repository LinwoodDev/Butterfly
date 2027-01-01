import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/file_system/create_note.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/files/entity.dart';
import 'package:butterfly/views/files/view.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:lw_sysapi/lw_sysapi.dart' show SelectedFile;
import 'package:material_ui/material_ui.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/file_system.dart';
import '../../helpers/mocks.dart';

class _TrackingDocumentSystem extends TypedDirectoryFileSystem<NoteFile> {
  int directoryFetches = 0;
  final reads = <(String, bool)>[];
  Completer<void>? beforeFileContents;
  Completer<void>? beforeNextFetch;
  Completer<void>? afterNextSnapshot;

  _TrackingDocumentSystem(MockFileSystem super.fileSystem)
    : super.raw(
        onEncode: encodeNoteFile,
        onDecode: decodeNoteFile,
        config: const MockFileSystemConfig(),
      );

  @override
  Future<FileSystemEntity<NoteFile>?> readAsset(
    String path, {
    bool readData = true,
    bool forceRemote = false,
  }) async {
    reads.add((normalizePath(path), readData));
    final barrier = beforeFileContents;
    if (readData && barrier != null) await barrier.future;
    return super.readAsset(path, readData: readData, forceRemote: forceRemote);
  }

  @override
  Stream<FileSystemEntity<NoteFile>?> fetchAsset(
    String path, {
    int listLevel = oneListLevel,
    bool readData = true,
    bool forceRemote = false,
    bool absolute = false,
  }) async* {
    if (normalizePath(path) == normalizePath('/notes')) directoryFetches++;
    final barrier = beforeNextFetch;
    final partial = afterNextSnapshot;
    beforeNextFetch = null;
    afterNextSnapshot = null;
    if (barrier != null) await barrier.future;
    var first = true;
    await for (final asset in super.fetchAsset(
      path,
      listLevel: listLevel,
      readData: readData,
      forceRemote: forceRemote,
      absolute: absolute,
    )) {
      yield asset;
      if (first && partial != null) await partial.future;
      first = false;
    }
  }
}

class _MockTemplateSystem extends Mock implements TemplateFileSystem {}

class _TrackingFileSystem extends MockButterflyFileSystem {
  final storage = FailingNameCheckFileSystem();
  late final documents = _TrackingDocumentSystem(storage);
  TemplateFileSystem? templates;

  @override
  TemplateFileSystem buildTemplateSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => templates ?? super.buildTemplateSystem(storage, forceRecreate);

  @override
  DocumentFileSystem buildDocumentSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => documents;
}

void main() {
  late _TrackingFileSystem fileSystem;
  late MockSettingsCubit settings;
  late GlobalKey<FilesViewState> viewKey;

  setUpAll(() => registerFallbackValue(AssetLocation.empty));

  setUp(() async {
    fileSystem = _TrackingFileSystem();
    settings = configureFileSystemSettings(fileSystem);
    viewKey = GlobalKey<FilesViewState>();
    for (final name in ['Alpha', 'Beta']) {
      await createTestNote(fileSystem.documents, '/notes/$name.bfly');
    }
  });

  Future<void> pumpFiles(
    WidgetTester tester, {
    bool grid = false,
    bool hideExtension = false,
  }) async {
    when(() => settings.state).thenReturn(
      ButterflySettings(
        showThumbnails: false,
        gridView: grid,
        hideExtension: hideExtension,
      ),
    );
    await tester.pumpWidget(
      buildFileSystemTestApp(
        fileSystem: fileSystem,
        child: SingleChildScrollView(
          child: FilesView(key: viewKey, initialPath: '/notes'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder asset(String path) =>
      find.byKey(ValueKey(AssetLocation(path: '/notes/$path')));

  Finder item(String name) => asset('$name.bfly');

  Finder renameField(String name) =>
      find.descendant(of: item(name), matching: find.byType(TextField));

  String renameText(WidgetTester tester, String name) =>
      tester.widget<TextField>(renameField(name)).controller!.text;

  Future<void> edit(WidgetTester tester, String name, {String? text}) async {
    await startFileRename(tester, item(name));
    if (text != null) await tester.enterText(renameField(name), text);
  }

  Future<void> select(WidgetTester tester, String name) async {
    tester.widget<FileEntityItem>(item(name)).onSelected(true);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, String name) async {
    await tester.tap(
      find.descendant(of: item(name), matching: find.byTooltip('Save')),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpFilesPage(
    WidgetTester tester, {
    required SortBy sortBy,
    bool grid = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 750));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    when(() => settings.state).thenReturn(
      ButterflySettings(
        sortBy: sortBy,
        sortOrder: SortOrder.ascending,
        gridView: grid,
        showThumbnails: true,
      ),
    );
    await tester.pumpWidget(
      buildFileSystemTestApp(
        fileSystem: fileSystem,
        child: FilesView(
          key: viewKey,
          initialPath: '/notes',
          isMobile: true,
          isPage: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void mockEmptyTemplates() {
    final templates = _MockTemplateSystem();
    fileSystem.templates = templates;
    when(() => templates.initialize()).thenAnswer((_) async {});
    when(() => templates.getFiles()).thenAnswer((_) async => []);
    when(() => templates.getDefaultFile(any())).thenAnswer((_) async => null);
  }

  testWidgets('cancelling a template import does not create a note', (
    tester,
  ) async {
    mockEmptyTemplates();
    await pumpFiles(tester);
    final draft = await DocumentDefaults.createTemplate(name: 'Draft');
    final importing = viewKey.currentState!.importSelectedFiles([
      SelectedFile(name: 'Draft.bfly', read: () async => draft.exportAsBytes()),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    await importing;
    expect(await fileSystem.documents.getAsset('/notes/Draft.bfly'), isNull);
    expect(item('Draft'), findsNothing);
  });

  for (final zip in [false, true]) {
    testWidgets(
      'refreshes once after importing ${zip ? 'a ZIP' : 'multiple files'}',
      (tester) async {
        mockEmptyTemplates();
        await pumpFiles(tester);
        final archive = Archive();
        final files = <SelectedFile>[];
        for (final name in ['Gamma', 'Delta']) {
          final bytes = DocumentDefaults.createDocument(name: name)
              .exportAsBytes();
          final path = '$name.bfly';
          archive.addFile(ArchiveFile.bytes(path, bytes));
          files.add(SelectedFile(name: path, read: () async => bytes));
        }
        final importing = viewKey.currentState!.importSelectedFiles(
          zip
              ? [
                  SelectedFile(
                    name: 'notes.zip',
                    read: () async =>
                        ZipEncoder(password: 'secret').encodeBytes(archive),
                  ),
                ]
              : files,
        );
        if (zip) {
          await tester.pumpAndSettle();
          await tester.enterText(
            find.descendant(
              of: find.byType(NameDialog),
              matching: find.byType(EditableText),
            ),
            'secret',
          );
          await tester.tap(find.text('Open'));
        }
        await tester.pumpAndSettle();
        await importing;
        expect(fileSystem.documents.directoryFetches, 2);
        expect(item('Gamma'), findsOneWidget);
        expect(item('Delta'), findsOneWidget);
      },
    );
  }

  for (final grid in [false, true]) {
    testWidgets(
      '${grid ? 'grid' : 'list'} shows the full names of folders with dots',
      (tester) async {
        await createTestNote(
          fileSystem.documents,
          '/notes/Folder.with.dot/Child.bfly',
        );
        await pumpFiles(tester, grid: grid, hideExtension: true);

        expect(find.text('Folder.with.dot'), findsOneWidget);
        expect(find.text('Folder.with'), findsNothing);
        expect(find.text('Alpha'), findsOneWidget);
        expect(find.text('.bfly'), findsNothing);
      },
    );

    testWidgets(
      '${grid ? 'grid' : 'list'} page shows filenames while file contents load',
      (tester) async {
        final documents = fileSystem.documents;
        for (var index = 0; index < 100; index++) {
          final name = index.toString().padLeft(3, '0');
          await createTestNote(documents, '/notes/Note-$name.bfly');
        }
        await createTestNote(documents, '/notes/child/Nested.bfly');
        documents.reads.clear();
        final contents = Completer<void>();
        documents.beforeFileContents = contents;
        await pumpFilesPage(tester, sortBy: SortBy.name, grid: grid);

        expect(item('Alpha'), findsOneWidget);
        expect(item('Note-099'), findsNothing);
        expect(documents.reads.first, ('/notes', false));
        expect(
          documents.reads.map((read) => read.$1),
          isNot(contains('/notes/child')),
        );
        expect(documents.reads.any((read) => read.$2), isTrue);
        contents.complete();
        await tester.pumpAndSettle();
        expect(documents.reads.length, lessThan(25));
        expect(
          documents.reads,
          isNot(contains(('/notes/Note-099.bfly', true))),
        );

        final initialReads = documents.reads.length;
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -550));
        await tester.pumpAndSettle();
        expect(documents.reads.length, greaterThan(initialReads));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('grid actions have an opaque backing over thumbnails', (
    tester,
  ) async {
    final note = NoteData(Archive())
        .setMetadata(DocumentDefaults.createMetadata(name: 'Alpha'))
        .setThumbnail(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
          ),
        );
    await fileSystem.documents.updateFile('/notes/Alpha.bfly', note.toFile());
    await pumpFilesPage(tester, sortBy: SortBy.name, grid: true);
    final actions = find.descendant(
      of: item('Alpha'),
      matching: find.byTooltip('Actions'),
    );
    expect(actions, findsOneWidget);
    final backdrop = find.ancestor(
      of: actions,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Material &&
            widget.shape is CircleBorder &&
            widget.color?.a == 1,
      ),
    );
    expect(backdrop, findsOneWidget);
  });

  testWidgets('list keeps tap targets in place while note details load', (
    tester,
  ) async {
    final documents = fileSystem.documents;
    final note = NoteData(Archive())
        .setMetadata(DocumentDefaults.createMetadata(name: 'Alpha'))
        .setThumbnail(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
          ),
        );
    await documents.updateFile('/notes/Alpha.bfly', note.toFile());
    final contents = Completer<void>();
    documents.beforeFileContents = contents;
    await pumpFilesPage(tester, sortBy: SortBy.name);

    final preview = find.descendant(
      of: item('Alpha'),
      matching: find.byType(Image),
    );
    expect(preview, findsNothing);
    final first = tester.getRect(item('Alpha'));
    final second = tester.getRect(item('Beta'));
    contents.complete();
    await tester.pumpAndSettle();

    expect(preview, findsOneWidget);
    for (final label in ['Modified', 'Created']) {
      expect(
        find.descendant(of: item('Alpha'), matching: find.byTooltip(label)),
        findsOneWidget,
      );
    }
    expect(tester.getRect(item('Alpha')), first);
    expect(tester.getRect(item('Beta')), second);
  });

  Future<void> reverseAscending(WidgetTester tester) async {
    when(() => settings.changeSortOrder(SortOrder.descending))
        .thenAnswer((_) async {});
    await tester.tap(find.byTooltip('Ascending'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Descending'), findsOneWidget);
  }

  testWidgets('name direction applies within folders and files', (
    tester,
  ) async {
    for (final folder in ['Zulu', 'Gamma']) {
      await createTestNote(fileSystem.documents, '/notes/$folder/Child.bfly');
    }
    await pumpFilesPage(tester, sortBy: SortBy.name);
    List<String> paths() => tester
        .widgetList<FileEntityItem>(find.byType(FileEntityItem))
        .map((row) => row.entity.fileName)
        .toList();
    expect(paths(), ['Gamma', 'Zulu', 'Alpha.bfly', 'Beta.bfly']);
    await reverseAscending(tester);
    expect(paths(), ['Zulu', 'Gamma', 'Beta.bfly', 'Alpha.bfly']);
  });

  for (final sortBy in [SortBy.created, SortBy.modified]) {
    testWidgets(
      '$sortBy orders dates in both directions after metadata loads',
      (tester) async {
        final documents = fileSystem.documents;
        for (final (name, day) in [('Alpha', 2), ('Beta', 1)]) {
          final note = NoteData(Archive()).setMetadata(
            FileMetadata(
              name: name,
              type: NoteFileType.document,
              fileVersion: kFileVersion,
              createdAt: DateTime.utc(
                2026,
                1,
                sortBy == SortBy.created ? day : 3 - day,
              ),
              updatedAt: DateTime.utc(
                2026,
                2,
                sortBy == SortBy.modified ? day : 3 - day,
              ),
            ),
          );
          await documents.updateFile('/notes/$name.bfly', note.toFile());
        }
        final contents = Completer<void>();
        documents.beforeFileContents = contents;
        await pumpFilesPage(tester, sortBy: sortBy);
        double top(String name) => tester.getTopLeft(item(name)).dy;
        expect(top('Alpha'), lessThan(top('Beta')));

        contents.complete();
        await tester.pumpAndSettle();
        expect(top('Beta'), lessThan(top('Alpha')));
        await reverseAscending(tester);
        expect(top('Alpha'), lessThan(top('Beta')));
      },
    );
  }

  for (final grid in [false, true]) {
    testWidgets(
      '${grid ? 'grid' : 'list'} rename preserves other edits and selection without fetching',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1200, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpFiles(tester, grid: grid);
        await select(tester, 'Alpha');
        await edit(tester, 'Beta', text: 'Unsubmitted edit');
        await edit(tester, 'Alpha', text: 'Zeta');
        await save(tester, 'Alpha');

        expect(fileSystem.documents.directoryFetches, 1);
        expect(item('Alpha'), findsNothing);
        expect(item('Zeta'), findsOneWidget);
        expect(tester.widget<FileEntityItem>(item('Zeta')).selected, isTrue);
        expect(renameText(tester, 'Beta'), 'Unsubmitted edit');
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          await fileSystem.documents.getAsset('/notes/Zeta.bfly'),
          isA<FileSystemFile<NoteFile>>(),
        );

        await edit(tester, 'Zeta', text: 'Gamma');
        await save(tester, 'Zeta');
        expect(fileSystem.documents.directoryFetches, 1);
        expect(await fileSystem.documents.getAsset('/notes/Zeta.bfly'), isNull);
        expect(item('Gamma'), findsOneWidget);
      },
    );
  }

  testWidgets('refresh keeps rows and unfinished edits while fetching', (
    tester,
  ) async {
    await pumpFiles(tester);
    await edit(tester, 'Beta', text: 'Unsubmitted edit');
    final barrier = Completer<void>();
    fileSystem.documents.beforeNextFetch = barrier;
    viewKey.currentState!.reloadFileSystem();
    await tester.pump();
    await tester.pump();
    expect(fileSystem.documents.directoryFetches, 2);
    expect(item('Alpha'), findsOneWidget);
    expect(renameText(tester, 'Beta'), 'Unsubmitted edit');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    barrier.complete();
    await tester.pumpAndSettle();
    expect(renameText(tester, 'Beta'), 'Unsubmitted edit');
  });

  testWidgets('refresh clears selections for files that no longer exist', (
    tester,
  ) async {
    await pumpFiles(tester);
    await select(tester, 'Alpha');
    await fileSystem.documents.deleteAsset('/notes/Alpha.bfly');
    viewKey.currentState!.reloadFileSystem();
    await tester.pumpAndSettle();
    expect(item('Alpha'), findsNothing);
    expect(tester.widget<FileEntityItem>(item('Beta')).selected, isNull);
    expect(find.byTooltip('Deselect'), findsNothing);
  });

  testWidgets('a pending refresh cannot undo a completed rename', (
    tester,
  ) async {
    await pumpFiles(tester);
    final partial = Completer<void>();
    fileSystem.documents.afterNextSnapshot = partial;
    viewKey.currentState!.reloadFileSystem();
    await tester.pumpAndSettle();
    await edit(tester, 'Alpha', text: 'Zeta');
    await save(tester, 'Alpha');
    partial.complete();
    await tester.pumpAndSettle();
    expect(item('Alpha'), findsNothing);
    expect(item('Zeta'), findsOneWidget);
    expect(item('Beta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('creating a folder keeps the existing rows without fetching', (
    tester,
  ) async {
    await pumpFiles(tester);
    await edit(tester, 'Beta', text: 'Unsubmitted edit');
    await tester.tap(find.byTooltip('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New folder'));
    await tester.pumpAndSettle();
    final dialog = find.byType(NameDialog);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'Other',
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.byType(ElevatedButton)),
    );
    await tester.pumpAndSettle();
    expect(fileSystem.documents.directoryFetches, 1);
    expect(asset('Other'), findsOneWidget);
    expect(renameText(tester, 'Beta'), 'Unsubmitted edit');
  });

  testWidgets('a failed folder rename keeps the edit available for retry', (
    tester,
  ) async {
    await createTestNote(fileSystem.documents, '/notes/Folder/Child.bfly');
    await pumpFiles(tester);
    final folder = asset('Folder');
    await startFileRename(tester, folder);
    final field = find.descendant(of: folder, matching: find.byType(TextField));
    await tester.enterText(field, 'Renamed');
    fileSystem.storage.rejectNames = true;
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final strings = AppLocalizations.of(viewKey.currentContext!);
    expect(find.text(strings.assetRenameFailed), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, 'Renamed');
    fileSystem.storage.rejectNames = false;
    await tester.tap(
      find.descendant(of: folder, matching: find.byTooltip('Save')),
    );
    await tester.pumpAndSettle();
    expect(asset('Renamed'), findsOneWidget);
  });

  Future<void> createDraft(WidgetTester tester) async {
    await fileSystem.buildTemplateSystem().createFile(
      'template',
      await DocumentDefaults.createTemplate(name: 'Test template'),
    );
    await pumpFiles(tester);
    await tester.tap(find.byTooltip('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(CreateNoteDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(field, 'Draft');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('new note reports a failed destination check', (tester) async {
    fileSystem.storage.rejectNames = true;
    await createDraft(tester);
    final strings = AppLocalizations.of(viewKey.currentContext!);
    expect(find.text(strings.noteCreationFailed), findsOneWidget);
    expect(item('Draft'), findsNothing);
  });

  testWidgets('new remote notes enable automatic thumbnails on reopen', (
    tester,
  ) async {
    const remote = DavRemoteStorage(username: 'user', url: 'https://dav.test');
    when(() => settings.getRemote()).thenReturn(remote);
    await createDraft(tester);
    expect(item('Draft'), findsOneWidget);
    final states = DocumentStateService(
      fileSystem.buildDocumentStateSystem(remote),
    );
    final location = AssetLocation(
      remote: remote.identifier,
      path: '/notes/Draft.bfly',
    );
    final state = await states.load(
      pathKey: documentStatePathKey(location, remoteStorage: true),
    );
    expect(state?.autoThumbnail, isTrue);
  });

  for (final isTextBased in [false, true]) {
    testWidgets(
      'creating a ${isTextBased ? 'text' : 'binary'} note preserves its title and previews a safe filename',
      (tester) async {
        final suffix = isTextBased ? '.tbfly' : '.bfly';
        const title = 'This / That: "What?"';
        const safeName = 'This _ That_ _What__';
        final template = await DocumentDefaults.createTemplate(
          name: 'Test template',
        );
        final templates = _MockTemplateSystem();
        fileSystem.templates = templates;
        when(() => templates.initialize()).thenAnswer((_) async {});
        when(() => templates.getFiles()).thenAnswer(
          (_) async => [
            FileSystemFile(
              const AssetLocation(path: 'template.bfly'),
              data: template,
            ),
          ],
        );
        when(() => templates.getDefaultFile(any()))
            .thenAnswer((_) async => template);
        final existing = await createTestNote(
          fileSystem.documents,
          '/notes/$safeName$suffix',
        );
        await pumpFiles(tester);
        await tester.tap(find.byTooltip('Create'));
        await tester.pumpAndSettle();
        if (isTextBased) {
          await tester.tap(find.text('Create raw note'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Test template'));
        } else {
          await tester.tap(find.text('New note'));
        }
        await tester.pumpAndSettle();
        final dialog = find.byType(CreateNoteDialog);
        final field = find.descendant(
          of: dialog,
          matching: find.byType(TextFormField),
        );
        await tester.enterText(field, title);
        await tester.pumpAndSettle();
        expect(find.textContaining('$safeName$suffix'), findsOneWidget);
        expect(
          find.textContaining('replaced with underscores'),
          findsOneWidget,
        );

        await tester.enterText(field, 'Valid title');
        await tester.pumpAndSettle();
        expect(
          find.textContaining('replaced with underscores'),
          findsOneWidget,
        );
        expect(find.text('Valid title$suffix'), findsOneWidget);
        await tester.enterText(field, title);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(dialog, findsNothing);
        final created = await fileSystem.documents.getAsset(
          '/notes/$safeName (1)$suffix',
        ) as FileSystemFile<NoteFile>?;
        expect(created?.data?.display()?.name, title);
        expect(asset('$safeName (1)$suffix'), findsOneWidget);
        final unchanged = await fileSystem.documents.getAsset(
          existing.path,
        ) as FileSystemFile<NoteFile>?;
        expect(unchanged?.data?.data, existing.data!.data);
        expect(fileSystem.documents.directoryFetches, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'navigation clears selection and does not show the old folder while loading',
    (tester) async {
      await createTestNote(fileSystem.documents, '/notes/Other/Child.bfly');
      await pumpFiles(tester);
      await select(tester, 'Alpha');
      final barrier = Completer<void>();
      fileSystem.documents.beforeNextFetch = barrier;
      tester.widget<FileEntityItem>(asset('Other')).onTap();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(item('Alpha'), findsNothing);
      expect(find.byTooltip('Deselect'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      barrier.complete();
      await tester.pumpAndSettle();
      expect(asset('Other/Child.bfly'), findsOneWidget);
    },
  );

  testWidgets(
    'deleting a selected entry keeps other rows and clears selection',
    (tester) async {
      await pumpFiles(tester);
      await select(tester, 'Alpha');
      await tester.tap(find.byTooltip('Delete').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(fileSystem.documents.directoryFetches, 1);
      expect(item('Alpha'), findsNothing);
      expect(await fileSystem.documents.getAsset('/notes/Alpha.bfly'), isNull);
      expect(item('Beta').hitTestable(), findsOneWidget);
      expect(tester.widget<FileEntityItem>(item('Beta')).selected, isNull);
      expect(find.byTooltip('Deselect'), findsNothing);
    },
  );

  testWidgets(
    'a rename completing after navigation does not change the new directory',
    (tester) async {
      await createTestNote(fileSystem.documents, '/notes/Other/Child.bfly');
      final renamed = Completer<void>();
      when(
        () => settings.moveAssetReferences(
          any(),
          any(),
          directory: any(named: 'directory'),
        ),
      ).thenAnswer((_) => renamed.future);
      await pumpFiles(tester);
      await edit(tester, 'Alpha', text: 'Zeta');
      await save(tester, 'Alpha');
      tester.widget<FileEntityItem>(asset('Other')).onTap();
      await tester.pumpAndSettle();
      renamed.complete();
      await tester.pumpAndSettle();
      expect(item('Zeta'), findsNothing);
      expect(asset('Other/Child.bfly'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
