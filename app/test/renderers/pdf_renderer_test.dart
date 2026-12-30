import 'dart:async';
import 'dart:convert';
import 'dart:math' show pi;
import 'dart:typed_data';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:butterfly/api/image.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:dart_leap/dart_leap.dart' show SRGBColor;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mocktail/mocktail.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:xml/xml.dart';

import '../helpers/mocks.dart';

class _Assets extends Mock implements AssetService {}

class _State extends Mock implements DocumentLoaded {}

class _Controller extends Mock implements EditorController {}

class _Engine extends Mock implements PdfrxEntryFunctions {}

class _Pdf extends Mock implements PdfDocument {}

class _Page extends Mock implements PdfPage {}

class _Raster extends Mock implements PdfImage {}

Future<Image> _paintPdf(PdfRenderer renderer, NoteData document) async {
  final recorder = PictureRecorder();
  renderer.build(
    Canvas(recorder),
    const Size(10, 10),
    document,
    const DocumentPage(),
    const DocumentInfo(),
    const CameraTransform(),
  );
  final picture = recorder.endRecording();
  try {
    final preview = await picture.toImage(10, 10);
    addTearDown(preview.dispose);
    return preview;
  } finally {
    picture.dispose();
  }
}

Future<List<num>> _centerPixel(Image preview) async {
  final png = await encodePng(preview);
  final pixel = img.decodePng(Uint8List.sublistView(png!))!.getPixel(5, 5);
  return [pixel.r, pixel.g, pixel.b, pixel.a];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('opens an embedded PDF without copying its asset bytes', () async {
    final originalEngine = PdfrxEntryFunctions.instance;
    final engine = _Engine();
    PdfrxEntryFunctions.instance = engine;
    addTearDown(() => PdfrxEntryFunctions.instance = originalEngine);
    final pdf = _Pdf();
    final bytes = Uint8List.fromList([1, 2, 3]);
    registerFallbackValue(Uint8List(0));
    when(() => engine.openData(any(that: same(bytes))))
        .thenAnswer((_) async => pdf);
    when(() => pdf.dispose()).thenAnswer((_) async {});
    final (note, source) = NoteData(Archive()).importPdf(bytes);
    final assets = AssetService();
    addTearDown(assets.dispose);

    expect(await assets.getPdfDocument(source, note), same(pdf));
  });

  test('SVG embeds only the cropped pixels of the selected PDF page', () async {
    final bytes = Uint8List.fromList(
      utf8.encode('%PDF-1.7 private second page'),
    );
    final (document, source) = NoteData(Archive()).importPdf(bytes);
    final assets = _Assets();
    final pdf = _Pdf();
    final page = _Page();
    final raster = _Raster();
    when(() => assets.getPdfDocument(source, document))
        .thenAnswer((_) async => pdf);
    when(() => pdf.pages).thenReturn([_Page(), page]);
    when(
      () => page.render(
        x: 0,
        y: 0,
        width: 10,
        height: 10,
        fullWidth: 10,
        fullHeight: 10,
      ),
    ).thenAnswer((_) async => raster);
    when(() => raster.width).thenReturn(10);
    when(() => raster.height).thenReturn(10);
    // BGRA. Only the green right half should appear in the export.
    when(() => raster.pixels).thenReturn(
      Uint8List.fromList([
        for (var i = 0; i < 100; i++)
          if (i % 10 < 5) ...[0, 0, 255, 255] else ...[0, 255, 0, 255],
      ]),
    );
    final cubit = RendererCubit(MockSettingsCubit());
    addTearDown(cubit.close);
    final element = PdfElement(source: source, page: 1, width: 10, height: 10);
    final renderer = PdfRenderer(element);
    final hidden = PdfRenderer(element.copyWith(page: 0), 'hidden');
    final annotation = PenRenderer(
      PenElement(points: const [PathPoint(6, 2), PathPoint(9, 8)]),
    );
    addTearDown(renderer.dispose);
    addTearDown(hidden.dispose);
    addTearDown(annotation.dispose);
    final xml = await cubit.renderSVG(
      document,
      const DocumentPage(),
      const SvgExportOptions(width: 5, height: 10, x: 5),
      assetService: assets,
      cameraViewport: CameraViewport.unbaked(
        unbakedElements: [hidden, renderer, annotation],
      ),
      invisibleLayers: {'hidden'},
    );
    final image = xml.findAllElements('image').single;
    expect(image.nextElementSibling?.name.local, 'path');
    final href = image.getAttribute('xlink:href')!;
    expect(href, startsWith('data:image/png;base64,'));
    expect(href, isNot(contains(base64Encode(bytes))));
    final png = img.decodePng(UriData.parse(href).contentAsBytes())!;
    expect([png.width, png.height], [5, 10]);
    expect(png.getPixel(2, 4).g, 255);
    expect(png.getPixel(2, 4).r, 0);
    expect(renderer.image, isNull);
    verify(() => raster.dispose()).called(1);
  });

  test('SVG preserves a PDF element narrower than one pixel', () async {
    final document = NoteData(Archive());
    final assets = _Assets();
    final pdf = _Pdf();
    final page = _Page();
    final raster = _Raster();
    when(() => assets.getPdfDocument('narrow.pdf', document))
        .thenAnswer((_) async => pdf);
    when(() => pdf.pages).thenReturn([page]);
    when(
      () => page.render(
        x: 0,
        y: 0,
        width: 1,
        height: 500,
        fullWidth: 1,
        fullHeight: 500,
      ),
    ).thenAnswer((_) async => raster);
    when(() => raster.width).thenReturn(1);
    when(() => raster.height).thenReturn(500);
    when(() => raster.pixels)
        .thenReturn(Uint8List(500 * 4)..fillRange(0, 500 * 4, 255));
    final renderer = PdfRenderer(
      PdfElement(source: 'narrow.pdf', width: 0.5, height: 500),
    );
    final cubit = RendererCubit(MockSettingsCubit());
    addTearDown(renderer.dispose);
    addTearDown(cubit.close);
    final xml = await cubit.renderSVG(
      document,
      const DocumentPage(),
      const SvgExportOptions(width: 10, height: 500),
      assetService: assets,
      cameraViewport: CameraViewport.unbaked(unbakedElements: [renderer]),
    );
    final image = xml.findAllElements('image').single;
    final href = image.getAttribute('xlink:href')!;
    final png = img.decodePng(UriData.parse(href).contentAsBytes())!;
    expect([png.width, png.height], [1, 500]);
    expect(png.getPixel(0, 250).a, 255);
    verify(() => raster.dispose()).called(1);
  });

  test(
    'SVG fails without embedding the source when PDF loading fails',
    () async {
      final assets = _Assets();
      final document = NoteData(Archive());
      when(() => assets.getPdfDocument('missing.pdf', document))
          .thenAnswer((_) async => null);
      final renderer = PdfRenderer(
        PdfElement(source: 'missing.pdf', width: 10, height: 10),
      );
      final cubit = RendererCubit(MockSettingsCubit());
      addTearDown(renderer.dispose);
      addTearDown(cubit.close);
      await expectLater(
        cubit.renderSVG(
          document,
          const DocumentPage(),
          const SvgExportOptions(width: 10, height: 10),
          assetService: assets,
          cameraViewport: CameraViewport.unbaked(unbakedElements: [renderer]),
        ),
        throwsStateError,
      );
    },
  );

  test('PDF raster finishing after hiding is released', () async {
    final document = NoteData(Archive());
    final assets = _Assets();
    final state = _State();
    final controller = _Controller();
    final pdf = _Pdf();
    final page = _Page();
    final raster = _Raster();
    final rendering = Completer<PdfImage?>();
    final started = Completer<void>();
    when(() => state.assetService).thenReturn(assets);
    when(() => state.data).thenReturn(document);
    when(() => assets.getPdfDocument('test.pdf', document))
        .thenAnswer((_) async => pdf);
    when(() => pdf.pages).thenReturn([page]);
    when(
      () => page.render(
        x: 0,
        y: 0,
        width: 10,
        height: 10,
        fullWidth: 10,
        fullHeight: 10,
      ),
    ).thenAnswer((_) {
      started.complete();
      return rendering.future;
    });
    final renderer = PdfRenderer(
      PdfElement(source: 'test.pdf', width: 10, height: 10),
    );
    final visible = renderer.onVisible(
      controller,
      state,
      const CameraTransform(),
      Size.zero,
    );
    await started.future;
    renderer.onHidden(controller, state, const CameraTransform(), Size.zero);
    rendering.complete(raster);
    await visible;
    expect(renderer.image, isNull);
    expect(renderer.renderedScale, isNull);
    verify(() => raster.dispose()).called(1);
    verifyNever(() => raster.pixels);
    renderer.dispose();
  });

  test(
    'loading PDF pages use their paper color until the raster arrives',
    () async {
      final document = NoteData(Archive());
      final element = PdfElement(source: 'test.pdf', width: 10, height: 10);
      final normal = PdfRenderer(element);
      final inverted = PdfRenderer(element.copyWith(invert: true));
      final custom = PdfRenderer(
        element.copyWith(background: const SRGBColor(0xff123456)),
      );
      addTearDown(normal.dispose);
      addTearDown(inverted.dispose);
      addTearDown(custom.dispose);

      final assets = _Assets();
      final state = _State();
      final loading = Completer<PdfDocument?>();
      when(() => state.data).thenReturn(document);
      when(() => state.assetService).thenReturn(assets);
      when(() => assets.getPdfDocument('test.pdf', document))
          .thenAnswer((_) => loading.future);
      final visible = normal.onVisible(
        _Controller(),
        state,
        const CameraTransform(),
        Size.zero,
      );
      expect(await _centerPixel(await _paintPdf(normal, document)), [
        255,
        255,
        255,
        255,
      ]);
      expect(await _centerPixel(await _paintPdf(inverted, document)), [
        0,
        0,
        0,
        255,
      ]);
      expect(await _centerPixel(await _paintPdf(custom, document)), [
        0x12,
        0x34,
        0x56,
        255,
      ]);
      loading.complete(null);
      await visible;
      expect(await _centerPixel(await _paintPdf(normal, document)), [
        158,
        158,
        158,
        255,
      ]);
    },
  );

  for (final invert in [false, true]) {
    group('PDF raster (invert: $invert)', () {
      final document = NoteData(Archive());
      late _State state;
      late _Controller controller;
      late PdfRenderer renderer;
      setUp(() async {
        final assets = _Assets();
        state = _State();
        controller = _Controller();
        final pdf = _Pdf();
        final page = _Page();
        final raster = _Raster();
        when(() => state.assetService).thenReturn(assets);
        when(() => state.data).thenReturn(document);
        when(() => assets.getPdfDocument('test.pdf', document))
            .thenAnswer((_) async => pdf);
        when(() => pdf.pages).thenReturn([page]);
        when(
          () => page.render(
            x: 0,
            y: 0,
            width: 10,
            height: 10,
            fullWidth: 10,
            fullHeight: 10,
          ),
        ).thenAnswer((_) async => raster);
        when(() => raster.width).thenReturn(10);
        when(() => raster.height).thenReturn(10);
        // Opaque red in PDFium's BGRA byte order.
        when(() => raster.pixels).thenReturn(
          Uint8List.fromList([
            for (var i = 0; i < 100; i++) ...[0, 0, 255, 255],
          ]),
        );
        renderer = PdfRenderer(
          PdfElement(source: 'test.pdf', width: 10, height: 10, invert: invert),
        );
        addTearDown(renderer.dispose);
        await renderer.onVisible(
          controller,
          state,
          const CameraTransform(),
          Size.zero,
        );
        verify(() => raster.dispose()).called(1);
      });

      test('SVG removes pixels outside a rotated viewport', () async {
        final cubit = RendererCubit(MockSettingsCubit());
        addTearDown(cubit.close);
        final original = renderer.image;
        final xml = await cubit.renderSVG(
          document,
          const DocumentPage(),
          const SvgExportOptions(width: 7, height: 7, y: 5, rotation: pi / 4),
          assetService: state.assetService,
          cameraViewport: CameraViewport.unbaked(unbakedElements: [renderer]),
        );
        final href = xml
            .findAllElements('image')
            .single
            .getAttribute('xlink:href')!;
        final png = img.decodePng(UriData.parse(href).contentAsBytes())!;
        expect(png.getPixel(0, 0).a, 0);
        final center = png.getPixel(5, 5);
        expect(center.a, 255);
        expect(center.r, invert ? 0 : 255);
        expect(renderer.image, same(original));
        expect(original!.debugDisposed, isFalse);
      });

      test('PDF image ownership is released once', () {
        final image = renderer.image;
        expect(image, isNotNull);
        expect(renderer.renderedScale, 1);
        final preview =
            renderer.transform(position: Offset.zero)! as PdfRenderer;
        expect(preview.image, same(image));
        preview.dispose();
        preview.dispose();
        expect(image!.debugDisposed, isFalse);
        renderer.dispose();
        renderer.dispose();
        expect(image.debugDisposed, isTrue);
      });

      test('preview retains PDF pixels after hiding the renderer', () async {
        final preview = await _paintPdf(renderer, document);
        // Offscreen previews release temporary renderers before PNG readback.
        renderer.onHidden(
          controller,
          state,
          const CameraTransform(),
          const Size(10, 10),
        );
        expect(renderer.image, isNull);
        expect(
          await _centerPixel(preview),
          invert ? [0, 255, 255, 255] : [255, 0, 0, 255],
        );
      });
    });
  }

  test('negative PDF scale keeps mirrored bounds', () {
    final renderer = PdfRenderer(
      PdfElement(source: 'test.pdf', width: 100, height: 50),
    );

    final mirrored = renderer.transform(scaleX: -1)!;

    expect(mirrored.rotation, 0);
    expect(mirrored.rect, const Rect.fromLTWH(-100, 0, 100, 50));
    expect(
      (mirrored.element.constraints as ScaledElementConstraints).scaleX,
      -1,
    );
  });

  test('mirrored PDF remains stable through a subsequent transform', () {
    final renderer = PdfRenderer(
      PdfElement(source: 'test.pdf', width: 100, height: 50),
    );

    final mirrored = renderer.transform(scaleX: -1)!;
    const delta = Offset(17, 29);
    final moved = mirrored.transform(center: mirrored.rect!.center + delta)!;
    expect(moved.rect, mirrored.rect!.shift(delta));
    expect(moved.element.constraints, mirrored.element.constraints);

    final resized = mirrored.transform(scaleX: 2)!;

    expect(resized.rotation, 0);
    expect(resized.rect, const Rect.fromLTWH(-100, 0, 200, 50));
    expect(
      (resized.element.constraints as ScaledElementConstraints).scaleX,
      -2,
    );
  });
}
