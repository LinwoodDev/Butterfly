import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/views/toolbar/color.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/pdf_annotations.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_leap/material_leap.dart'
    show WindowCubit, SRGBColor, LeapLocalizations;
import 'package:mocktail/mocktail.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:pdfrx_plus/pdfrx_plus.dart';

import '../helpers/mocks.dart';

class _Context extends Mock implements EventContext {}

class _FileSystem extends MockButterflyFileSystem {
  @override
  Future<PackItem<ColorPalette>?> findDefaultPalette([
    ExternalStorage? storage,
  ]) async => PackItem(
    const PackAssetLocation('test', 'colors'),
    NoteData(Archive()),
    ColorPalette(colors: const [SRGBColor(0xffcc4422)]),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late NoteData note;
  late PdfElement pdf;
  late Offset start, end;
  setUpAll(() async {
    configurePdfrxPlus();
    Pdfrx.cacheDirectoryPath = '.';
    await pdfrxFlutterInitialize();
    await initializePdfrxPlus();
    final source = await PdfDocument.createNew(sourceName: 'page.pdf');
    try {
      final sheet = await source.editor.addPage(width: 300, height: 400);
      await sheet.addObjects([
        PdfDrawText(
          'Butterfly notes',
          transform: const PdfAffineTransform.translation(20, 350),
        ),
      ]);
      final text = await sheet.loadStructuredText();
      Offset center(int index) {
        final p = text.charRects[index].center;
        return Offset(p.x * 4 / 3, (400 - p.y) * 4 / 3);
      }

      start = center(0);
      end = center(text.fullText.indexOf('notes') + 4);
      final (data, path) = NoteData(Archive())
          .importPdf(await source.encodePdf());
      note = data;
      pdf = PdfElement(id: 'pdf', source: path, width: 400, height: 1600 / 3);
    } finally {
      await source.dispose();
    }
  });

  testWidgets('draw and comment on the canvas, then undo and leave PDF mode', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final fs = _FileSystem();
    final settings = fs.settingsCubit;
    when(() => settings.state)
        .thenReturn(const ButterflySettings(autosave: false));
    when(() => settings.stream).thenAnswer((_) => const Stream.empty());
    final camera = TransformCubit(1, settings: settings);
    final controller = EditorController(
      settings,
      camera,
      CameraViewport.unbaked(unbakedElements: [PdfRenderer(pdf)]),
    );
    final window = WindowCubit(fullScreen: false);
    final page = DocumentPage(
      layers: [
        DocumentLayer(id: 'pdf', content: [pdf]),
        const DocumentLayer(id: 'notes'),
      ],
    );
    final (data, id) = note
        .setInfo(DocumentInfo(tools: [HandTool(id: 'hand')]))
        .setPage(page, 'A');
    final bloc = DocumentBloc(
      fs,
      controller,
      window,
      data,
      const AssetLocation(path: 'note.bfly'),
      null,
      page,
      id,
      false,
      'notes',
    );
    addTearDown(() async {
      await bloc.close();
      await controller.close();
      await window.close();
    });
    final events = _Context();
    when(() => events.getDocumentBloc()).thenReturn(bloc);
    when(() => events.getToolState())
        .thenAnswer((_) => controller.toolCubit.state);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      },
    );
    when(() => events.getState())
        .thenAnswer((_) => (bloc.state as DocumentLoadSuccess));
    when(() => events.getCameraTransform()).thenAnswer((_) => camera.state);
    when(() => events.refreshForegrounds())
        .thenAnswer((_) => bloc.refreshForegrounds());
    final tools = controller.toolCubit;
    await tools.changeTool(controller, bloc, index: 0, allowBake: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          LeapLocalizations.delegate,
        ],
        builder: (context, child) => MultiRepositoryProvider(
          providers: [
            RepositoryProvider<ButterflyFileSystem>.value(value: fs),
            RepositoryProvider<SettingsCubit>.value(value: settings),
            RepositoryProvider<DocumentBloc>.value(value: bloc),
          ],
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            when(() => events.buildContext).thenReturn(context);
            return Scaffold(
              body: StreamBuilder(
                stream: tools.stream,
                builder: (context, snapshot) => SizedBox(
                  height: 48,
                  child:
                      tools.state.temporaryToolbar ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.runAsync(() async {
      final hand = tools.getHandler() as HandHandler;
      await hand.onTapUp(
        TapUpDetails(kind: .mouse, globalPosition: start, localPosition: start),
        events,
      );
    });
    await tester.pumpAndSettle();
    final handler = tools.state.temporaryHandler! as PdfPageHandler;
    expect(find.byType(Dialog), findsNothing);
    PdfElement current() => bloc.state.page!.content.single as PdfElement;
    Future<void> waitForEdits(int count, {String? comment, int? color}) async {
      for (
        var i = 0;
        i < 100 &&
            (current().annotationChanges.length != count ||
                (color != null &&
                    !current().annotationChanges.values.any(
                      (e) => e['color'] == color,
                    )) ||
                (comment != null &&
                    !current().annotationChanges.values.any(
                      (e) => e['text'] == comment,
                    )));
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(current().annotationChanges, hasLength(count));
      if (color != null) {
        expect(
          current().annotationChanges.values.map((e) => e['color']),
          contains(color),
        );
      }
      if (comment != null) {
        expect(
          current().annotationChanges.values.map((e) => e['text']),
          contains(comment),
        );
      }
    }

    await tester.tap(find.byTooltip('Copy'));
    await tester.pumpAndSettle();
    expect(copied, 'Butterfly');
    await tester.runAsync(() async {
      await handler.onPointerDown(PointerDownEvent(position: end), events);
      handler.onPointerMove(PointerMoveEvent(position: start), events);
      handler.onPointerUp(PointerUpEvent(position: start), events);
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Copy'));
    expect(copied, 'Butterfly notes');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Color'));
    // Flush the toolbar stream created by the native PDF gesture above.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    tester
        .widget<ColorToolbarView>(find.byType(ColorToolbarView))
        .onChanged(const SRGBColor(0xff00cc55));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Highlighter'));
    await waitForEdits(1);
    expect(current().annotationChanges.values.single['boxes'], isNotEmpty);
    expect(current().annotationChanges.values.single['color'], 0xff00cc55);
    await tester.pumpAndSettle();
    await handler.onPointerDown(PointerDownEvent(position: start), events);
    handler.onPointerUp(PointerUpEvent(position: start), events);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete'), findsOneWidget);
    // A second tap reaches the underlying text. A third returns to the highlight.
    for (final action in ['Copy', 'Delete']) {
      await tester.runAsync(() async {
        await handler.onPointerDown(PointerDownEvent(position: start), events);
        handler.onPointerUp(PointerUpEvent(position: start), events);
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
      expect(find.byTooltip(action), findsOneWidget, reason: action);
    }
    await tester.tap(find.byTooltip('Color'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    tester
        .widget<ColorToolbarView>(find.byType(ColorToolbarView))
        .onChanged(const SRGBColor(0xffcc00ff));
    await waitForEdits(1, color: 0xffcc00ff);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Signature'), findsNothing);
    await tester.tap(find.byTooltip('Pen'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await handler.onPointerDown(
        const PointerDownEvent(position: Offset(50, 90)),
        events,
      );
      handler.onPointerMove(
        const PointerMoveEvent(position: Offset(95, 120)),
        events,
      );
      handler.onPointerUp(
        const PointerUpEvent(position: Offset(95, 120)),
        events,
      );
    });
    await waitForEdits(2);
    expect(current().annotationChanges.values.last['ink'].first, [37.5, 332.5]);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Comment'));
    await tester.pumpAndSettle();
    await handler.onPointerDown(
      const PointerDownEvent(position: Offset(170, 170)),
      events,
    );
    handler.onPointerUp(
      const PointerUpEvent(position: Offset(170, 170)),
      events,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Hello');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await waitForEdits(3);
    expect(
      current().annotationChanges.values.map((e) => e['text']),
      contains('Hello'),
    );
    expect(current().source, pdf.source);
    expect(current().id, pdf.id);
    expect(pdf.annotationChanges, isEmpty);
    await tester.tap(find.byTooltip('Select'));
    await tester.pumpAndSettle();
    await handler.onPointerDown(
      const PointerDownEvent(position: Offset(170, 170)),
      events,
    );
    handler.onPointerUp(
      const PointerUpEvent(position: Offset(170, 170)),
      events,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsWidgets);
    await tester.enterText(find.byType(TextFormField), 'Updated');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await waitForEdits(3, comment: 'Updated');
    bloc.sendUndo();
    await waitForEdits(3, comment: 'Hello');
    await tester.binding.setSurfaceSize(const Size(900, 640));
    await tester.pumpAndSettle();
    expect(find.text('Comment'), findsOneWidget);
    await tester.tap(find.text('Pen'));
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await tester.pumpAndSettle();
    final palette = tester.widget<ColorToolbarView>(
      find.byType(ColorToolbarView),
    );
    palette.onChanged(const SRGBColor(0xff2244cc));
    palette.onStrokeWidthChanged!(4.5);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await handler.onPointerDown(
        const PointerDownEvent(position: Offset(40, 290)),
        events,
      );
      handler.onPointerMove(
        const PointerMoveEvent(position: Offset(115, 290)),
        events,
      );
      handler.onPointerUp(
        const PointerUpEvent(position: Offset(115, 290)),
        events,
      );
    });
    await waitForEdits(4);
    final ink = current().annotationChanges.values.last;
    expect(ink['color'], 0xff2244cc);
    expect(ink['width'], 4.5);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await handler.onPointerDown(
      const PointerDownEvent(position: Offset(70, 290)),
      events,
    );
    handler.onPointerUp(
      const PointerUpEvent(position: Offset(70, 290)),
      events,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    final edit = tester.widget<ColorToolbarView>(find.byType(ColorToolbarView));
    expect(edit.strokeWidth, 4.5);
    edit.onChanged(const SRGBColor(0xffcc4422));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save'));
    await waitForEdits(4, color: 0xffcc4422);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Export PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Current PDF page'), findsOneWidget);
    expect(find.text('All PDF pages'), findsOneWidget);
    await tester.tapAt(const Offset(20, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(tools.state.temporaryHandler, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
