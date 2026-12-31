import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/import/confirmation.dart';
import 'package:butterfly/dialogs/import/pages.dart';
import 'package:butterfly/dialogs/load.dart';
import 'package:butterfly/helpers/pdf.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly/services/logger.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/area_size_picker.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pdfrx/pdfrx.dart';

import '../helpers/import.dart';
import '../helpers/mocks.dart';

class _Engine extends Mock implements PdfrxEntryFunctions {}

class _Document extends Mock implements PdfDocument {}

class _Page extends Mock implements PdfPage {}

class _Raster extends Mock implements PdfImage {}

void main() {
  late PdfrxEntryFunctions originalEngine;
  late _Engine engine;
  late _Document pdf;
  late _Page page;
  late ImportService service;
  final bytes = Uint8List.fromList([1, 2, 3]);

  setUp(() {
    originalEngine = PdfrxEntryFunctions.instance;
    engine = _Engine();
    PdfrxEntryFunctions.instance = engine;
    pdf = _Document();
    page = _Page();
    when(() => pdf.pages).thenReturn([page]);
    when(() => pdf.dispose()).thenAnswer((_) async {});
    when(() => page.width).thenReturn(2000);
    when(() => page.height).thenReturn(1000);
    when(() => engine.openData(bytes)).thenAnswer((_) async => pdf);
  });

  tearDown(() => PdfrxEntryFunctions.instance = originalEngine);

  Future<void> mount(WidgetTester tester, {bool spreadPages = false}) async {
    final settings = MockSettingsCubit();
    when(
      () => settings.state,
    ).thenReturn(ButterflySettings(spreadPages: spreadPages, autosave: false));
    when(() => settings.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: settings,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            LeapLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              service = ImportService(context);
              return const Scaffold();
            },
          ),
        ),
      ),
    );
  }

  Future<void> closeError(WidgetTester tester) async {
    final dialog = find.byType(UnknownImportConfirmationDialog);
    expect(dialog, findsOneWidget);
    expect(find.byType(LoadingDialog), findsNothing);
    await tester.tap(
      find.descendant(of: dialog, matching: find.byType(TextButton)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('PDF opening shows loading before the engine completes', (
    tester,
  ) async {
    await mount(tester);
    final opening = Completer<PdfDocument>();
    when(() => engine.openData(bytes)).thenAnswer((_) => opening.future);
    final importing = service.importPdf(
      bytes,
      DocumentDefaults.createDocument(),
    );
    await tester.pump();
    expect(find.byType(LoadingDialog), findsOneWidget);
    opening.completeError(
      StateError('PDF open failed'),
      StackTrace.fromString('pdf.openData'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('PDF open failed'), findsOneWidget);
    PackageInfo.setMockInitialValues(
      appName: 'Butterfly',
      packageName: 'butterfly',
      version: '2.6.0',
      buildNumber: '212',
      buildSignature: '',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/device_info'),
      (call) async => throw PlatformException(code: 'unavailable'),
    );
    Uri? launched;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        launched = Uri.parse(call.arguments['url'] as String);
        return true;
      },
    );
    talker.warning('Test warning before report');
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    final preview = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .singleWhere((text) => text.data!.contains('2.6.0'))
        .data!;
    final logs = tester
        .widget<TextFormField>(find.byType(TextFormField))
        .initialValue!;
    expect(logs, contains('PDF open failed'));
    expect(logs, contains('pdf.openData'));
    expect(logs, contains('Test warning before report'));
    final edited = logs.replaceAll(
      'Test warning before report',
      'Edited warning',
    );
    await tester.enterText(find.byType(TextFormField), edited);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Include details'));
    await tester.pumpAndSettle();
    expect(launched!.host, 'go.linwood.dev');
    expect(launched!.path, '/butterfly/report');
    expect(launched!.queryParameters, {
      'version': '2.6.0',
      'platform': 'Android',
      'logs': [
        'System information',
        ...preview.split('\n').skip(1),
        '',
        edited.trim(),
      ].join('\n'),
    });
    await tester.tap(find.text('Stack trace'));
    await tester.pumpAndSettle();
    expect(find.text('pdf.openData'), findsOneWidget);
    await closeError(tester);
    expect(await importing, isNull);
  });

  testWidgets('document open preserves the PDF error and original trace', (
    tester,
  ) async {
    await mount(tester);
    final loader = ImportService(service.context, rethrowImportErrors: true);
    final error = StateError('PDF open failed');
    final trace = StackTrace.fromString('pdf.openData');
    when(() => engine.openData(bytes))
        .thenAnswer((_) => Future.error(error, trace));
    final result = loader.importPdf(bytes, DocumentDefaults.createDocument());
    try {
      await result;
      fail('Expected the PDF error to reach the document loader');
    } catch (caught, stack) {
      expect(caught, same(error));
      expect(stack.toString(), startsWith('pdf.openData'));
    }
    await tester.pumpAndSettle();
    expect(find.byType(UnknownImportConfirmationDialog), findsNothing);
  });

  testWidgets('PDF batch keeps each file asset and its areas', (tester) async {
    await mount(tester);
    final otherBytes = Uint8List.fromList([4, 5, 6]);
    when(() => engine.openData(otherBytes)).thenAnswer((_) async => pdf);
    final importing = service.importBatch(
      [
        (AssetFileType.pdf, bytes, 'first'),
        (AssetFileType.pdf, otherBytes, 'second'),
      ],
      document: DocumentDefaults.createDocument(),
      advanced: false,
    );
    await tester.pumpAndSettle();
    final result = (await importing)!;
    final elements = result.elements.cast<PdfElement>();
    expect(elements.length, 2);
    expect(elements.first.source, isNot(elements.last.source));
    expect(result.assets[elements.first.source], bytes);
    expect(result.assets[elements.last.source], otherBytes);
    expect(elements.map((e) => e.position.y), [
      0,
      closeTo(1333.3333333333, 1e-8),
    ]);
    expect(result.areas.map((e) => e.position.y), [
      0,
      closeTo(1333.3333333333, 1e-8),
    ]);
    expect(result.exportPresets.map((e) => e.name), ['first', 'second']);
    expect(find.byType(LoadingDialog), findsNothing);
  });

  test('only new PDF imports defer creating their first page', () {
    final pdf = ImportService.createImportDocument(
      'application/pdf',
      name: 'A',
    );
    expect(pdf.name, 'A');
    expect(pdf.getPages(), isEmpty);
    expect(ImportService.createImportDocument('PDF').getPages(), isEmpty);
    expect(ImportService.createImportDocument('png').getPages(), hasLength(1));
    expect(DocumentDefaults.createDocument().getPages(), hasLength(1));
  });

  testWidgets('a PDF batch keeps the empty template page and its background', (
    tester,
  ) async {
    await mount(tester, spreadPages: true);
    final background = Background.texture(
      texture: const SurfaceTexture.pattern(boxWidth: 42),
    );
    final template = await DocumentDefaults.createTemplate(
      backgrounds: [background],
    );
    final pending = service.importBatch(
      [(AssetFileType.pdf, bytes, 'A'), (AssetFileType.pdf, bytes, 'A')],
      document: template.createDocument(),
      advanced: false,
    );
    await tester.pumpAndSettle();
    final result = (await pending)!;
    final saved = (await tester.runAsync(result.export))!;
    expect(saved.getPages(), ['', 'A 1', 'A 1 1']);
    final presets = saved.getInfo()!.exportPresets;
    expect(
      presets.map((e) => e.areas.single.page),
      saved.getPages(true).skip(1),
    );
    expect(saved.getFirstPage()!.content, isEmpty);
    for (final id in saved.getPages(true)) {
      expect(
        saved.getPage(id)!.backgrounds.single.toJson(),
        background.toJson(),
      );
    }
  });

  late Future<ImportResult?> importing;
  Future<void> openPdfSelection(WidgetTester tester, NoteData document) async {
    when(() => pdf.pages).thenReturn([page, page]);
    when(() => page.width).thenReturn(144);
    when(() => page.height).thenReturn(72);
    final raster = _Raster();
    when(() => raster.width).thenReturn(2);
    when(() => raster.height).thenReturn(1);
    when(() => raster.pixels).thenReturn(Uint8List(8));
    late Completer<void> previewsReady;
    var completedPreviews = 0;
    when(() => raster.dispose()).thenAnswer((_) {
      if (++completedPreviews == 2) previewsReady.complete();
    });
    when(
      () => page.render(width: 144, height: 72, fullWidth: 144, fullHeight: 72),
    ).thenAnswer((_) async => raster);

    await tester.runAsync(() async {
      previewsReady = Completer<void>();
      importing = service.importPdf(
        bytes,
        document,
        position: const Offset(12, 34),
      );
      await previewsReady.future.timeout(const Duration(seconds: 10));
    });
    await tester.pumpAndSettle();
  }

  for (final spreadPages in [false, true]) {
    testWidgets(
      'standalone PDF preserves areas, presets and order (spread: $spreadPages)',
      (tester) async {
        await mount(tester, spreadPages: spreadPages);
        when(() => pdf.pages).thenReturn([page, page]);
        final pending = service.import(.pdf, bytes, advanced: false);
        await tester.pumpAndSettle();
        final result = (await pending)!;
        final saved = (await tester.runAsync(
          () async =>
              NoteData.fromData((await result.export()).exportAsBytes()),
        ))!;
        final pageIds = saved.getPages(true);
        expect(pageIds, hasLength(spreadPages ? 2 : 1));
        final pages = pageIds.map((id) => saved.getPage(id)!).toList();
        for (final page in pages) {
          expect(
            page.backgrounds.single.toJson(),
            DocumentDefaults.createPage().backgrounds.single.toJson(),
          );
        }
        final elements = pages.expand((e) => e.content).cast<PdfElement>();
        expect(elements.map((e) => e.page), [0, 1]);
        expect(saved.getAsset(elements.first.source), bytes);
        expect(pages.expand((e) => e.areas), hasLength(2));
        final preset = saved.getInfo()!.exportPresets.single;
        expect(preset.areas, hasLength(2));
        for (final (index, entry) in preset.areas.indexed) {
          expect(entry.page, pageIds[spreadPages ? index : 0]);
          expect(
            saved.getPage(entry.page)!.getAreaByName(entry.name)!.position,
            elements.elementAt(index).position,
          );
        }
      },
    );

    for (final removeAll in [false, if (spreadPages) true]) {
      testWidgets(
        'PDF presets keep bounds without areas (spread: $spreadPages, cleared: $removeAll)',
        (tester) async {
          await mount(tester, spreadPages: spreadPages);
          final destination = DocumentDefaults.createDocument()
              .addPage(const DocumentPage(), 'Page 1')
              .$1;
          final bloc = await openImportEditor(tester, destination);
          if (removeAll) {
            await tester.runAsync(() async {
              final cleared = bloc.stream
                  .cast<DocumentLoadSuccess>()
                  .firstWhere((state) => state.data.getPages().isEmpty);
              for (final id in destination.getPages(true)) {
                bloc.add(PageRemoved(id));
              }
              await cleared.timeout(const Duration(seconds: 5));
            });
          }
          service = ImportService(service.context, bloc: bloc);
          await openPdfSelection(
            tester,
            (bloc.state as DocumentLoadSuccess).data,
          );
          await tester.tap(find.text('More options'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Create areas'));
          await tester.tap(find.text('Create areas'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Import'));
          await tester.pumpAndSettle();
          final result = (await tester.runAsync(
            () => importing.timeout(const Duration(seconds: 10)),
          ))!;
          expect(result.areas, isEmpty);
          expect(result.pages.expand((p) => p.$2.areas), isEmpty);
          final loaded = (await tester.runAsync(() async {
            final added = bloc.stream.cast<DocumentLoadSuccess>().firstWhere(
              (s) => s.page.content.isNotEmpty,
            );
            await result.submit();
            return await added.timeout(const Duration(seconds: 5));
          }))!;
          final source = DocumentExportSource(
            bloc,
            loaded,
            const ImageExportOptions(width: 100, height: 100),
          );
          final items = source.fromPreset(source.presets.single);
          expect(items, hasLength(2));
          final pageIds = loaded.data.getPages(true);
          for (final (index, item) in items.indexed) {
            expect(
              item.page,
              pageIds[spreadPages ? pageIds.length - 2 + index : 0],
            );
            expect(item.options.x, 12);
            expect(item.options.y, spreadPages ? 34 : 34 + 96 * index);
            expect(item.options.width, 192);
            expect(item.options.height, 96);
          }
        },
      );
    }

    testWidgets(
      'PDF import scales pages and areas with spreadPages=$spreadPages',
      (tester) async {
        if (spreadPages) {
          await tester.binding.setSurfaceSize(const Size(360, 420));
          addTearDown(() => tester.binding.setSurfaceSize(null));
        }
        await mount(tester, spreadPages: spreadPages);
        await openPdfSelection(tester, DocumentDefaults.createDocument());
        final importButton = find.widgetWithText(FilledButton, 'Import');
        expect(find.text('Import PDF'), findsOneWidget);
        expect(find.text('2 of 2 pages selected'), findsOneWidget);
        expect(find.text('Create areas'), findsNothing);

        await tester.tap(find.byTooltip('Deselect'));
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(importButton).onPressed, isNull);
        await tester.tap(find.byTooltip('Select all'));
        await tester.pumpAndSettle();
        final firstPage = find.text('Page 1');
        await tester.tap(firstPage);
        await tester.pumpAndSettle();
        expect(find.text('1 of 2 pages selected'), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.ancestor(of: firstPage, matching: find.byType(Card)),
            matching: find.byType(Checkbox),
          ),
        );
        await tester.pumpAndSettle();

        final scaleControl = find.ancestor(
          of: find.text('PDF scale'),
          matching: find.byType(ExactSlider),
        );
        await tester.ensureVisible(scaleControl);
        await tester.pumpAndSettle();
        final slider = tester.widget<Slider>(
          find.descendant(of: scaleControl, matching: find.byType(Slider)),
        );
        expect(slider.value, 100);
        expect(slider.min, 10);
        expect(slider.max, 1000);

        final percent = spreadPages ? 10 : 1000;
        await tester.enterText(
          find.descendant(of: scaleControl, matching: find.byType(TextField)),
          '$percent',
        );
        await tester.pump();
        if (!spreadPages) {
          await tester.tap(find.text('More options'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Create export preset'));
          await tester.ensureVisible(find.text('Invert'));
          await tester.tap(find.text('Invert'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('More options'));
          await tester.tap(find.text('More options'));
          await tester.pumpAndSettle();
        }
        await tester.tap(importButton);
        await tester.pumpAndSettle();
        final result = (await tester.runAsync(
          () => importing.timeout(const Duration(seconds: 10)),
        ))!;
        await tester.pumpAndSettle();

        final importedPages = result.pages.map((entry) => entry.$2);
        final elements =
            (spreadPages
                    ? importedPages.expand((page) => page.content)
                    : result.elements)
                .cast<PdfElement>()
                .toList();
        final areas = spreadPages
            ? importedPages.expand((page) => page.areas).toList()
            : result.areas;
        expect(elements.map((element) => element.page), [0, 1]);
        expect(areas.length, elements.length);
        for (final (index, element) in elements.indexed) {
          final area = areas[index];
          expect(element.width, closeTo(192 * percent / 100, 1e-9));
          expect(element.height, closeTo(96 * percent / 100, 1e-9));
          expect(area.width, element.width);
          expect(area.height, element.height);
          expect(area.position, element.position);
          expect(element.invert, !spreadPages);
          expect(result.assets[element.source], bytes);
        }
        expect(result.exportPresets.length, spreadPages ? 1 : 0);
        expect(elements.first.position, const Point(12.0, 34.0));
        if (!spreadPages) {
          expect(elements.last.position.y, 34 + elements.first.height);
        }
      },
    );

    testWidgets(
      'A4 PDF pages import at 96 units per inch with spreadPages=$spreadPages',
      (tester) async {
        await mount(tester, spreadPages: spreadPages);
        when(() => page.width).thenReturn(595.2755905511812);
        when(() => page.height).thenReturn(841.8897637795276);

        final importing = service.importPdf(
          bytes,
          DocumentDefaults.createDocument(),
          position: const Offset(12, 34),
          advanced: false,
        );
        await tester.pumpAndSettle();
        final result = (await importing)!;
        final importedPage = spreadPages ? result.pages.single.$2 : null;
        final element =
            (importedPage?.layers.single.content.single ??
                    result.elements.single)
                as PdfElement;
        final area = (importedPage?.areas ?? result.areas).single;

        expect(element.width, closeTo(793.7007874016, 1e-9));
        expect(element.height, closeTo(1122.5196850394, 1e-9));
        expect(
          canvasUnitsToPdfPoints(element.width),
          closeTo(page.width, 1e-9),
        );
        expect(
          canvasUnitsToPdfPoints(element.height),
          closeTo(page.height, 1e-9),
        );
        expect(area.width, closeTo(element.width, 1e-9));
        expect(area.height, closeTo(element.height, 1e-9));
        expect(element.position, const Point(12.0, 34.0));
        expect(area.position, element.position);
        expect(result.assets[element.source], bytes);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AreaSizePicker(
                width: area.width,
                height: area.height,
                onChanged: (_) {},
              ),
            ),
          ),
        );
        expect(
          tester
              .widget<DropdownMenuFormField<AreaSizePreset>>(
                find.byType(DropdownMenuFormField<AreaSizePreset>),
              )
              .initialValue,
          AreaSizePreset.a4,
        );
      },
    );
  }

  testWidgets('PDF import preserves existing document content and tools', (
    tester,
  ) async {
    await mount(tester);
    final existingPdf = PdfElement(
      id: 'existing-pdf',
      source: 'existing.pdf',
      width: 210,
      height: 297,
      position: const Point(10, 20),
    );
    final existingPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'existing-layer', content: [existingPdf]),
      ],
      areas: [const Area(width: 210, height: 297, position: Point(10, 20))],
    );
    final document = DocumentDefaults.createDocument(page: existingPage);
    final tools = document.getInfo()!.tools;
    final importing = service.importPdf(bytes, document, advanced: false);
    await tester.pumpAndSettle();
    final result = (await importing)!;

    expect(result.document, same(document));
    expect(result.document!.getPage(), existingPage);
    expect(result.document!.getInfo()!.tools, tools);
    expect(existingPdf.width, 210);
    expect(existingPdf.height, 297);
    expect(existingPdf.position, const Point(10, 20));
    final saved = (await tester.runAsync(result.export))!;
    expect(saved.getFirstPage()!.layers.first, existingPage.layers.first);
    expect(saved.getFirstPage()!.areas.first, existingPage.areas.first);
    expect(saved.getInfo()!.tools, tools);
    await mount(tester, spreadPages: true);
    final spread = service.importPdf(bytes, document, advanced: false);
    await tester.pumpAndSettle();
    final distributed = (await spread)!;
    final exported = (await tester.runAsync(distributed.export))!;
    expect(exported.getFirstPage(), existingPage);
    expect(exported.getPages(), hasLength(2));
  });

  for (final returnsNull in [false, true]) {
    testWidgets(
      'preview ${returnsNull ? 'null result' : 'failure'} closes loading and allows retry',
      (tester) async {
        await mount(tester);
        when(
          () => page.render(
            width: any(named: 'width'),
            height: any(named: 'height'),
            fullWidth: any(named: 'fullWidth'),
            fullHeight: any(named: 'fullHeight'),
          ),
        ).thenAnswer((_) async {
          if (returnsNull) return null;
          throw StateError('PDF render failed');
        });
        final importing = service.importPdf(
          bytes,
          DocumentDefaults.createDocument(),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ImportPagesDialog), findsNothing);
        await closeError(tester);
        expect(await importing, isNull);
        verify(() => pdf.dispose()).called(1);
        verify(
          () => page.render(
            width: 512,
            height: 256,
            fullWidth: 512,
            fullHeight: 256,
          ),
        ).called(1);

        final retry = service.importPdf(
          bytes,
          DocumentDefaults.createDocument(),
          advanced: false,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 10));
        final result = await retry;
        expect(result, isNotNull);
        expect(result!.elements.length + result.pages.length, 1);
        await tester.pumpAndSettle();
        expect(find.byType(LoadingDialog), findsNothing);
        verify(() => pdf.dispose()).called(1);
      },
    );
  }
}
