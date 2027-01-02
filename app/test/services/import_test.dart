import 'dart:convert';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/helpers/element.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:material_leap/material_leap.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/import.dart';
import '../helpers/mocks.dart';

class _Clipboard extends Mock implements ClipboardManager {}

class _Placement extends Mock implements EventContext {}

void main() {
  testWidgets('opening a ready note only reads pages on demand', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final note = DocumentDefaults.createDocument()
        .setRawPage(utf8.encode('{'), 'Broken')
        .$1;
    final result = ImportResult.ready(
      service: ImportService(tester.element(find.byType(Scaffold))),
      document: note,
    );
    expect(await result.export(), same(note));
    expect(() => result.pages, throwsFormatException);
  });

  testWidgets('undo keeps presets for the elements left on the first page', (
    tester,
  ) async {
    final document = DocumentDefaults.createDocument(createDefaultPage: false);
    final bloc = await openImportEditor(tester, document);
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final result = ImportResult(
      service: ImportService(tester.element(find.byType(Scaffold)), bloc: bloc),
      document: document,
      elements: [ShapeElement(id: 'cover')],
      pages: const [('Other', DocumentPage())],
      exportPresets: const [
        ExportPreset(name: 'Cover', areas: [AreaPreset()]),
        ExportPreset(
          name: 'Other',
          areas: [AreaPreset(page: 'Other')],
        ),
      ],
    );
    final state = (await tester.runAsync(() async {
      final added = bloc.stream.cast<DocumentLoadSuccess>().firstWhere(
        (state) => state.data.getPages().length == 2,
      );
      await result.submit();
      return added.timeout(const Duration(seconds: 5));
    }))!;
    expect(
      state.info.exportPresets.map((e) => e.areas.single.page),
      state.data.getPages(true),
    );
    bloc.undo();
    final previous = bloc.state as DocumentLoadSuccess;
    expect(previous.page.content.single.id, 'cover');
    expect(previous.info.exportPresets.single.name, 'Cover');
  });

  for (final interactive in [false, true]) {
    testWidgets(
      'mixed imports survive save, undo and redo (interactive: $interactive)',
      (tester) async {
        final original = DocumentDefaults.createDocument(
          page: const DocumentPage().mapLayer(
            'original',
            (layer) => layer.copyWith(content: [ShapeElement(id: 'old')]),
          ),
        );
        final bloc = await openImportEditor(tester, original);
        await tester.pumpWidget(
          RepositoryProvider<ButterflyFileSystem>.value(
            value: bloc.state.fileSystem,
            child: const MaterialApp(home: Scaffold()),
          ),
        );
        final service = ImportService(
          tester.element(find.byType(Scaffold)),
          bloc: bloc,
          useDefaultStorage: false,
        );
        final source = DocumentDefaults.createDocument(createDefaultPage: false)
            .addPage(const DocumentPage(), 'Other')
            .$1
            .setBundledPack(DocumentDefaults.createPack().setName('Inks'));
        const position = Offset(12, 34);
        final saved = await tester.runAsync(() async {
          final result = await service.importBatch(
            [
              (AssetFileType.rawText, utf8.encode('First\nline'), 'one'),
              (AssetFileType.note, source.exportAsBytes(), 'note'),
              (AssetFileType.rawText, utf8.encode('Second'), 'two'),
            ],
            document: original,
            position: interactive ? null : position,
            advanced: false,
          );
          final added = bloc.stream.firstWhere(
            (s) =>
                s is DocumentLoadSuccess && s.data.getPages().contains('Other'),
          );
          await result!.submit();
          if (interactive) {
            expect(
              (bloc.state as DocumentLoadSuccess).data.getPages(),
              original.getPages(),
            );
            final context = _Placement();
            when(() => context.getState())
                .thenReturn(bloc.state as DocumentLoadSuccess);
            when(() => context.getCameraTransform())
                .thenReturn(const CameraTransform());
            when(() => context.refresh()).thenAnswer((_) async {});
            when(() => context.delayedBake()).thenAnswer((_) async {});
            final handler =
                bloc.editorController.toolCubit.getHandler() as ImportHandler;
            await handler.onPointerUp(
              const PointerUpEvent(position: position),
              context,
            );
          }
          final state = await added.timeout(
            const Duration(seconds: 5),
          ) as DocumentLoadSuccess;
          return NoteData.fromData(await state.saveBytes());
        });
        final contents = saved!.getFirstPage()!.content;
        expect(contents.first.id, 'old');
        final labels = contents.whereType<TextElement>().toList();
        expect(labels, hasLength(2));
        expect(labels.first.position, const Point(12.0, 34.0));
        expect(labels.last.position.y, greaterThan(labels.first.position.y));
        expect(saved.getBundledPack('Inks')?.name, 'Inks');
        expect(saved.getPage('Other'), isNotNull);
        while (bloc.canUndo) {
          bloc.undo();
        }
        final restored = bloc.state as DocumentLoadSuccess;
        expect(restored.page, original.getFirstPage());
        expect(restored.data.getPages(), original.getPages());
        while (bloc.canRedo) {
          bloc.redo();
        }
        expect(
          (bloc.state as DocumentLoadSuccess).data.getFirstPage()!.content,
          contents,
        );
      },
    );
  }

  testWidgets(
    'advanced import preserves the selected pages, packs and their assets',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(),
        ),
      );
      var source = DocumentDefaults.createDocument(createDefaultPage: false);
      String addImage(int width) {
        final png = img.encodePng(img.Image(width: width, height: 1));
        final (updated, path) = source.importImage(png, 'png');
        source = updated;
        return path;
      }

      ImageElement element(String path) =>
          ImageElement(source: path, width: 1, height: 1);
      DocumentPage page(List<String> paths) => DocumentPage(
        layers: [DocumentLayer(content: paths.map(element).toList())],
      );

      final shared = addImage(1);
      final private = addImage(2);
      final tool = addImage(3);
      final library = addImage(4);
      (source, _) = source.addPage(page([shared]), 'Accept');
      (source, _) = source.addPage(page([shared, private, tool]), 'Exclude');
      source = source.setInfo(
        DocumentInfo(
          tools: [
            ImportTool(elements: [element(tool)], areas: const []),
          ],
        ),
      );
      for (final name in ['Watercolors', 'Inks']) {
        source = source.setBundledPack(
          DocumentDefaults.createPack().setName(name),
        );
      }

      final destination = DocumentDefaults.createDocument();
      final bloc = await openImportEditor(tester, destination);
      final importing = ImportService(
        tester.element(find.byType(Scaffold)),
        bloc: bloc,
        useDefaultStorage: false,
      ).importBfly(source.exportAsBytes(), document: destination);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Exclude'));
      await tester.tap(find.text('Packs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Watercolors'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final result = (await importing)!;
      expect(result.pages.map((entry) => entry.$1), ['Accept']);
      expect(result.packs.map((pack) => pack.name), ['Watercolors']);
      expect(result.assets.keys, unorderedEquals([shared, tool, library]));
      final exported = await result.export();
      expect(exported.getPages(), ['Accept']);
      expect(exported.getBundledPacks(), ['Watercolors']);
      expect(exported.getAsset(shared), source.getAsset(shared)!);
      expect(exported.getAsset(private), isNull);
      expect(exported.getAsset(tool), source.getAsset(tool)!);
      expect(exported.getAsset(library), source.getAsset(library)!);

      final saved = await tester.runAsync(() async {
        final added = bloc.stream.firstWhere(
          (state) =>
              state is DocumentLoadSuccess &&
              state.data.getPages().contains('Accept'),
        );
        await result.submit();
        final loaded = await added.timeout(
          const Duration(seconds: 5),
        ) as DocumentLoadSuccess;
        return NoteFile(await loaded.saveBytes()).load();
      });
      expect(saved!.getPages(), [...destination.getPages(), 'Accept']);
      expect(saved.getBundledPacks(), ['Watercolors']);
      expect(saved.getBundledPack('Watercolors')?.name, 'Watercolors');
      final image = saved.getPage('Accept')!.content.single as ImageElement;
      expect(saved.getAsset(image.source), source.getAsset(shared)!);
      expect(saved.getAsset(private), isNull);
      expect(saved.getAsset(tool), source.getAsset(tool)!);
      expect(saved.getAsset(library), source.getAsset(library)!);
    },
  );

  testWidgets('importing a pack into a note bundles it on export', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );
    final pack = DocumentDefaults.createPack().setName('Watercolors');
    final document = DocumentDefaults.createDocument();
    final importing = ImportService(
      context,
      useDefaultStorage: false,
    ).importBfly(pack.exportAsBytes(), document: document);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();
    final result = await importing;
    final exported = await tester.runAsync(() => result!.export());
    expect(exported!.getBundledPack('Watercolors')?.name, 'Watercolors');
  });

  testWidgets('pasting a copied image imports it into a different note', (
    tester,
  ) async {
    final png = img.encodePng(img.Image(width: 2, height: 3));
    final (source, path) = DocumentDefaults.createDocument().importImage(
      png,
      'png',
    );
    final page = DocumentPage(
      layers: [
        DocumentLayer(
          content: [ImageElement(source: path, width: 2, height: 3)],
        ),
      ],
    );
    final clipboard = _Clipboard();
    when(() => clipboard.getContent(types: any(named: 'types'))).thenReturn((
      type: AssetFileType.page.getMimeTypes().first,
      data: utf8.encode(jsonEncode(page.toDataJson(source))),
    ));
    late BuildContext context;
    await tester.pumpWidget(
      RepositoryProvider<ClipboardManager>.value(
        value: clipboard,
        child: Builder(
          builder: (value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final destination = DocumentDefaults.createDocument();
    expect(destination.getAsset(path), isNull);
    final pasted = await tester.runAsync(() async {
      final result = await ImportService(context)
          .importClipboard(destination, position: const Offset(15, 20));
      return result!.export();
    });
    final image = pasted!.getPage()!.content.single as ImageElement;
    expect(image.position, const Point<double>(15, 20));
    expect(pasted.getAsset(image.source), png);
  });

  testWidgets(
    'imported document titles cannot choose the destination directory',
    (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            LeapLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      );
      final source = DocumentDefaults.createDocument(name: '../outside');
      final fileSystem = buildMockDocumentFileSystem();
      final service = ImportService(
        context,
        path: 'imported',
        useDefaultStorage: false,
      );
      final importing = service.importArchive(
        source.exportAsBytes(),
        fileSystem: fileSystem,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'OK'));
      await tester.pumpAndSettle();
      expect(await importing, isTrue);
      expect(await fileSystem.getAsset('outside'), isNull);
      expect(await fileSystem.getAsset('imported/.._outside.bfly'), isNotNull);
    },
  );

  testWidgets('archives without notes remain unhandled', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var handled = false;
    final service = ImportService(
      tester.element(find.byType(SizedBox)),
      onImportHandled: () => handled = true,
      useDefaultStorage: false,
    );
    final archive = Archive()
      ..addFile(ArchiveFile.bytes('readme.txt', utf8.encode('Hello')));
    final result = await service.import(
      AssetFileType.archive,
      ZipEncoder().encodeBytes(archive),
      fileSystem: buildMockDocumentFileSystem(),
    );
    expect(result, isNull);
    expect(handled, isFalse);
  });

  for (final entry in [
    '../outside.bfly',
    'folder/../../outside.bfly',
    '/outside.bfly',
    r'..\outside.tbfly',
    r'C:\outside.bfly',
    'C:outside.bfly',
    r'\\server\share\outside.bfly',
    'safe.bfly:outside.bfly',
    'unsupported.bfly',
  ]) {
    testWidgets('archive rejects invalid entry $entry before writing files', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      );
      final source = DocumentDefaults.createDocument(name: 'Test').toFile();
      final archive = Archive()
        ..addFile(ArchiveFile.bytes('safe.bfly', source.data))
        ..addFile(ArchiveFile.bytes(entry, source.data));
      var bytes = ZipEncoder().encodeBytes(archive);
      if (entry == 'unsupported.bfly') {
        final decoded = ZipDecoder().decodeBytes(bytes);
        (decoded.last.rawContent as ZipFile).unsupportedMethod = 98; // PPMd
        bytes = ZipEncoder().encodeBytes(decoded);
      }
      final fileSystem = buildMockDocumentFileSystem();
      final service = ImportService(
        context,
        path: 'imported',
        useDefaultStorage: false,
      );
      expect(
        await service.importArchive(bytes, fileSystem: fileSystem),
        isFalse,
      );
      expect(await fileSystem.getAsset('imported/safe.bfly'), isNull);
      expect(await fileSystem.getAsset('outside.bfly'), isNull);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
    });
  }

  testWidgets('invalid .bfly metadata does not trigger a password retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    );
    final archive = Archive()
      ..addFile(ArchiveFile.string(kMetaArchiveFile, '{'));
    final service = ImportService(
      tester.element(find.byType(Scaffold)),
      useDefaultStorage: false,
    );
    final importing = service.importBfly(
      ZipEncoder(password: 'secret').encodeBytes(archive),
      advanced: false,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'secret');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Unknown import type'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(await importing, isNull);
  });

  testWidgets('encrypted .bfly opens after retrying a wrong password', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    );
    final note = DocumentDefaults.createDocument(name: 'Private')
        .changePassword('secret');
    final service = ImportService(
      tester.element(find.byType(Scaffold)),
      useDefaultStorage: false,
    );
    final importing = service.importBfly(note.exportAsBytes(), advanced: false);
    await tester.pumpAndSettle();
    expect(find.text('Encrypted'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'wrong');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect password. Try again.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'secret');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final result = await importing;
    expect(result?.document?.name, 'Private');
    expect(result?.document?.isEncrypted, isTrue);
  });

  for (final cancel in [true, false]) {
    testWidgets(
      'encrypted ZIP supports ${cancel ? 'cancel' : 'retry'} before writing',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(),
          ),
        );
        final note = DocumentDefaults.createDocument(name: 'Test');
        final protected = note.changePassword('inner').toFile();
        final archive = Archive()
          ..addFile(ArchiveFile.bytes('plain.bfly', note.exportAsBytes()))
          ..addFile(ArchiveFile.bytes('protected.bfly', protected.data));
        final fileSystem = buildMockDocumentFileSystem();
        var handled = false;
        final service = ImportService(
          tester.element(find.byType(Scaffold)),
          useDefaultStorage: false,
          onImportHandled: () => handled = true,
        );
        final importing = service.importArchive(
          ZipEncoder(password: 'outer').encodeBytes(archive),
          fileSystem: fileSystem,
        );
        await tester.pumpAndSettle();
        expect(find.text('Encrypted ZIP archive'), findsOneWidget);
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).obscureText,
          isTrue,
        );
        await tester.enterText(find.byType(EditableText), 'wrong');
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Incorrect ZIP password. Try again.'), findsOneWidget);
        expect(await fileSystem.getAsset('plain.bfly'), isNull);
        if (cancel) {
          await tester.tap(find.byType(TextButton));
          await tester.pumpAndSettle();
          expect(await importing, isFalse);
          expect(handled, isTrue);
          expect(await fileSystem.getAsset('plain.bfly'), isNull);
          expect(await fileSystem.getAsset('protected.bfly'), isNull);
          return;
        }
        await tester.enterText(find.byType(EditableText), 'outer');
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(await importing, isTrue);
        final plain =
            await fileSystem.getAsset('plain.bfly') as FileSystemFile<NoteFile>;
        expect(plain.data?.isEncrypted(), isFalse);
        final imported = await fileSystem.getAsset(
          'protected.bfly',
        ) as FileSystemFile<NoteFile>;
        expect(imported.data?.data, orderedEquals(protected.data));
        expect(imported.data?.load(password: 'inner')?.isValid, isTrue);
      },
    );
  }

  testWidgets(
    'archive import preserves text notes and encrypted documents together',
    (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      );

      final source = DocumentDefaults.createDocument(name: 'Encrypted')
          .changePassword('secret')
          .toFile();
      final text = DocumentDefaults.createDocument(name: 'Text')
          .exportAsTextBytes();
      final archive = Archive()
        ..addFile(ArchiveFile.bytes('folder/encrypted.bfly', source.data))
        ..addFile(ArchiveFile.bytes('folder/Text.TBFLY', text));
      final bytes = ZipEncoder().encodeBytes(archive);
      final fileSystem = buildMockDocumentFileSystem();
      final service = ImportService(
        context,
        path: 'imported',
        useDefaultStorage: false,
      );

      expect(
        await service.importArchive(bytes, fileSystem: fileSystem),
        isTrue,
      );

      final restored = await fileSystem.getAsset('imported/folder/Text.TBFLY');
      expect(
        (restored as FileSystemFile<NoteFile>).data!.data,
        orderedEquals(text),
      );
      final imported = await fileSystem.getAsset(
        'imported/folder/encrypted.bfly',
      );
      expect(imported, isA<FileSystemFile<NoteFile>>());
      expect(
        (imported as FileSystemFile<NoteFile>).data?.data,
        orderedEquals(source.data),
      );
      expect(imported.data?.load(password: 'secret')?.isValid, isTrue);
      expect(find.byType(Dialog), findsNothing);
    },
  );
}
