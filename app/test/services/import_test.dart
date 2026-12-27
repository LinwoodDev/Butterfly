import 'dart:convert';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/helpers/element.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly/models/defaults.dart';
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

import '../helpers/mocks.dart';
import 'recognition/onnx_fixture.dart';

class _Clipboard extends Mock implements ClipboardManager {}

void main() {
  testWidgets(
    'opening a model prompts for local installation without editing the note',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(),
        ),
      );
      final model = NoteData(Archive())
          .setMetadata(
            const FileMetadata(
              type: NoteFileType.model,
              name: 'Local handwriting',
            ),
          )
          .setHandwritingModel(
            const HandwritingModel(
              vocabulary: ['', 'a'],
              height: 2,
              maxWidth: 2,
            ),
            flattenModel(),
          );
      var handled = false;
      final importing =
          ImportService(
            tester.element(find.byType(Scaffold)),
            onImportHandled: () => handled = true,
          ).importBfly(
            model.exportAsBytes(),
            document: DocumentDefaults.createDocument(),
          );
      await tester.pumpAndSettle();
      expect(find.text('Import model'), findsOneWidget);
      expect(find.textContaining('Local handwriting'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await importing, isNull);
      expect(handled, isTrue);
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
      expect(await fileSystem.getAsset('imported/.._outside'), isNotNull);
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
    r'..\outside.bfly',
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
    'archive import preserves encrypted documents without a password',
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
      final archive = Archive()
        ..addFile(ArchiveFile.bytes('folder/encrypted.bfly', source.data));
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
