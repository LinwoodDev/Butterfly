import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/import/confirmation.dart';
import 'package:butterfly/dialogs/import/pages.dart';
import 'package:butterfly/dialogs/load.dart';
import 'package:butterfly/helpers/pdf.dart';
import 'package:butterfly/models/defaults.dart';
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
    when(() => settings.state)
        .thenReturn(ButterflySettings(spreadPages: spreadPages));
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
    final opened = (await tester.runAsync(result.export))!;
    expect(opened.getFirstPage()!.layers.first.content, hasLength(2));
    expect(opened.getFirstPage()!.areas, result.areas);
    expect(opened.getInfo()!.exportPresets, result.exportPresets);
    expect(find.byType(LoadingDialog), findsNothing);
  });

  for (final spreadPages in [false, true]) {
    testWidgets(
      'PDF import scales pages and areas with spreadPages=$spreadPages',
      (tester) async {
        if (spreadPages) {
          await tester.binding.setSurfaceSize(const Size(360, 420));
          addTearDown(() => tester.binding.setSurfaceSize(null));
        }
        await mount(tester, spreadPages: spreadPages);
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
          () => page.render(
            width: 144,
            height: 72,
            fullWidth: 144,
            fullHeight: 72,
          ),
        ).thenAnswer((_) async => raster);

        late Future<ImportResult?> importing;
        await tester.runAsync(() async {
          previewsReady = Completer<void>();
          importing = service.importPdf(
            bytes,
            DocumentDefaults.createDocument(),
            position: const Offset(12, 34),
          );
          await previewsReady.future.timeout(const Duration(seconds: 10));
        });
        await tester.pumpAndSettle();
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
        await tester.ensureVisible(find.text('More options'));
        await tester.tap(find.text('More options'));
        await tester.pumpAndSettle();
        final toggle = find.text(
          spreadPages ? 'Create export preset' : 'Create areas',
        );
        await tester.ensureVisible(toggle);
        await tester.pumpAndSettle();
        await tester.tap(toggle);
        if (!spreadPages) {
          await tester.ensureVisible(find.text('Invert'));
          await tester.tap(find.text('Invert'));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(find.text('More options'));
        await tester.tap(find.text('More options'));
        await tester.pumpAndSettle();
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
        expect(result.exportPresets, hasLength(spreadPages ? 0 : 1));
        final entries = result.exportPresets.singleOrNull?.areas;
        expect(areas.length, spreadPages ? elements.length : 0);
        for (final (index, element) in elements.indexed) {
          final area = spreadPages ? areas[index] : entries![index].area!;
          expect(element.width, closeTo(192 * percent / 100, 1e-9));
          expect(element.height, closeTo(96 * percent / 100, 1e-9));
          expect(area.width, element.width);
          expect(area.height, element.height);
          expect(area.position, element.position);
          expect(element.invert, !spreadPages);
          expect(result.assets[element.source], bytes);
        }
        if (!spreadPages) expect(entries, hasLength(2));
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
            (importedPage?.content.single ?? result.elements.single)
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

        final opened = (await tester.runAsync(result.export))!;
        final id = opened.getPages(true).single;
        final canvas = opened.getPage(id)!;
        expect(canvas.layers.map((l) => l.name), ['PDF', 'Note']);
        expect(canvas.layers.first.content.single, isA<PdfElement>());
        expect(canvas.layers.last.content, isEmpty);
        expect(canvas.areas.single, area);
        final entry = opened.getInfo()!.exportPresets.single.areas.single;
        expect(entry.page, id);
        expect(entry.name, area.name);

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
    final opened = (await tester.runAsync(result.export))!;
    expect(opened.getPage()!.layers.first, existingPage.layers.first);
    expect(opened.getPage()!.areas.first, existingPage.areas.first);
    expect(opened.getInfo()!.tools, tools);
    expect(existingPdf.width, 210);
    expect(existingPdf.height, 297);
    expect(existingPdf.position, const Point(10, 20));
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
