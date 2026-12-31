import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/packs/asset.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:pdfrx_plus/pdfrx_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

DocumentLayer _layer(String id, int color, {double width = 20}) =>
    DocumentLayer(
      id: id,
      content: [
        ShapeElement(
          id: 'shape-$id',
          firstPosition: const Point(0, 0),
          secondPosition: Point(width, 20),
          property: ShapeProperty(
            strokeWidth: 0,
            shape: RectangleShape(
              fillPaint: ElementPaint.solid(color: SRGBColor(color)),
            ),
          ),
        ),
      ],
    );

DocumentPage _page(int color, {double width = 20}) => DocumentPage(
  layers: [_layer('layer', color, width: width)],
  areas: [
    Area(name: 'Region', width: width, height: 20, position: const Point(0, 0)),
  ],
);

Future<DocumentBloc> _open(
  NoteData document,
  String currentId,
  DocumentPage active,
) async {
  SharedPreferences.setMockInitialValues({'autosave': false});
  final settings = SettingsCubit(await SharedPreferences.getInstance());
  final fileSystem = MockButterflyFileSystem(settingsCubit: settings);
  final window = WindowCubit(fullScreen: false), transform = TransformCubit(1);
  final assets = AssetService();
  final viewport = await CameraViewport.build(
    transform,
    document,
    assets,
    active,
  );
  final controller = EditorController(settings, transform, viewport);
  final bloc = DocumentBloc(
    fileSystem,
    controller,
    window,
    document,
    const AssetLocation(path: 'Notes.bfly'),
    assets,
    active,
    currentId,
  );
  addTearDown(() async {
    await bloc.close();
    await controller.close();
    await window.close();
    await settings.close();
  });
  return bloc;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SVG and PNG agree on the background of a rotated export', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsCubit(await SharedPreferences.getInstance());
    final transform = TransformCubit(1);
    final assets = AssetService();
    final document = NoteData(Archive());
    final page = DocumentPage(
      backgrounds: [
        Background.texture(
          texture: const SurfaceTexture.pattern(
            boxWidth: 10,
            boxXStroke: 2,
            boxXColor: SRGBColor.black,
            boxColor: SRGBColor(0x800000ff),
          ),
        ),
      ],
    );
    final viewport = await CameraViewport.build(
      transform,
      document,
      assets,
      page,
    );
    final controller = EditorController(settings, transform, viewport);
    addTearDown(() async {
      await controller.close();
      await assets.dispose();
      await settings.close();
    });

    const options = SvgExportOptions(
      width: 40,
      height: 36,
      x: 6,
      y: 5,
      scale: 2,
      rotation: pi / 2,
      padding: ExportPadding(left: 4, top: 6),
    );
    for (final renderBackground in [true, false]) {
      final export = options.copyWith(renderBackground: renderBackground);
      final renderer = controller.rendererCubit;
      final png = (await renderer.render(
        controller,
        document,
        page,
        const DocumentInfo(),
        export.toImageOptions(),
      ))!;
      final raster = img.decodePng(png.buffer.asUint8List())!;
      final svg = await renderer.renderSVG(
        document,
        page,
        export,
        assetService: assets,
      );
      final picture = await vg.loadPicture(
        SvgStringLoader(svg.toXmlString()),
        null,
      );
      final image = await picture.picture.toImage(raster.width, raster.height);
      addTearDown(picture.picture.dispose);
      addTearDown(image.dispose);
      final pixels = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final vector = img.decodePng(pixels.buffer.asUint8List())!;

      for (final output in [raster, vector]) {
        final line = output.getPixel(30, 14);
        final fill = output.getPixel(30, 10);
        expect([
          line.r,
          line.g,
          line.b,
          line.a,
        ], renderBackground ? [0, 0, 0, 255] : [0, 0, 0, 0]);
        expect([
          fill.r,
          fill.g,
          fill.b,
          fill.a,
        ], renderBackground ? [127, 127, 255, 255] : [0, 0, 0, 0]);
      }
    }
  });

  group('layer visibility', () {
    late DocumentBloc bloc;
    late String currentId, otherId;
    const options = ImageExportOptions(width: 20, height: 20);
    setUp(() async {
      final page = DocumentPage(
        layers: [
          _layer('selected', 0xffff0000),
          _layer('visible', 0xff00ff00),
          _layer('hidden', 0xff0000ff, width: 60),
        ],
      );
      final (first, id) = NoteData(Archive()).setPage(page, 'Drawing');
      final (document, other) = first.setPage(const DocumentPage(), 'Other');
      currentId = id;
      otherId = other;
      bloc = await _open(document, currentId, page);
      await bloc.load();
      final changed = bloc.stream.first;
      bloc.add(const LayerVisibilityChanged('hidden', false));
      await changed;
    });

    test(
      'batch size, pixels and SVG stay the same after changing pages',
      () async {
        Future<void> check() async {
          final state = bloc.state as DocumentLoadSuccess;
          expect(state.invisibleLayers, contains('hidden'));
          final source = DocumentExportSource(bloc, state, options);
          final item = (await source.items(.allPages)).first;
          expect(item.page, currentId);
          expect(item.options.width, 20);
          final raster = (await source.renderRaster(item))!;
          final index = (raster.width * 10 + 10) * 4;
          expect(Uint8List.sublistView(raster.bytes, index, index + 4), [
            0,
            255,
            0,
            255,
          ]);
          final svg = await source.renderSvg(item);
          expect(svg, contains('#00ff00'));
          expect(svg, isNot(contains('#0000ff')));
        }

        await check();
        final changed = bloc.stream.first;
        bloc.add(PageChanged(otherId));
        expect((await changed).pageName, otherId);
        await check();
      },
    );

    test(
      'raster previews use document visibility unless explicitly overridden',
      () async {
        final state = bloc.state as DocumentLoadSuccess;
        final controller = bloc.editorController;
        Future<List<int>> pixel([Set<String>? override]) async {
          final png = (await controller.rendererCubit.render(
            controller,
            state.data,
            state.page,
            state.info,
            options,
            docState: state,
            invisibleLayers: override,
          ))!;
          final image = img.decodePng(png.buffer.asUint8List())!;
          final center = image.getPixel(10, 10);
          return [center.r.toInt(), center.g.toInt(), center.b.toInt()];
        }

        expect(await pixel(), [0, 255, 0]);
        expect(await pixel(const {}), [0, 0, 255]);
      },
    );

    test(
      'component and thumbnail contain only visible selected elements',
      () async {
        final state = bloc.state as DocumentLoadSuccess;
        final selected = bloc.editorController.rendererCubit.renderers
            .where((renderer) => renderer.layer != 'visible')
            .toList();
        final component = await buildPackComponent(
          bloc,
          state,
          selected,
          const ui.Rect.fromLTWH(0, 0, 20, 20),
        );
        final element = component.elements.single as ShapeElement;
        expect(element.id, 'shape-selected');
        expect(element.firstPosition, const Point(-10, -10));
        final image = img.decodePng(component.thumbnail!)!;
        final center = image.getPixel(image.width ~/ 2, image.height ~/ 2);
        expect([center.r, center.g, center.b], [255, 0, 0]);
      },
    );
  });

  test(
    'PDF actions crop each placement of the active source, independent of zoom',
    () async {
      Pdfrx.cacheDirectoryPath = '.';
      configurePdfrxPlus();
      await pdfrxFlutterInitialize();
      await initializePdfrxPlus();
      final source = await PdfDocument.createNew(sourceName: 'crop.pdf');
      addTearDown(source.dispose);
      for (final text in ['first', 'second']) {
        final page = await source.editor.addPage(width: 75, height: 150);
        await page.addObjects([
          PdfDrawText(
            text,
            transform: const PdfAffineTransform.translation(8, 45),
          ),
        ]);
      }
      final (note, path) = NoteData(Archive())
          .importPdf(await source.encodePdf());
      final first = PdfElement(
        id: 'a',
        source: path,
        width: 100,
        height: 200,
        position: const Point(-45, 50),
      );
      final second = first.copyWith(
        id: 'b',
        page: 1,
        position: const Point(100, 400),
        constraints: const ElementConstraints.scaled(scaleX: 2, scaleY: 2),
      );
      DocumentPage withPdf(List<PadElement> elements) => DocumentPage(
        layers: [DocumentLayer(id: 'pdf', content: elements)],
      );
      final (base, current) = note.setPage(withPdf([]), 'A');
      final (data, other) = base.setPage(withPdf([second]), 'B');
      final active = withPdf([
        first,
        first.copyWith(
          id: 'c',
          source: 'another.pdf',
          position: const Point(400, 0),
        ),
      ]);
      final bloc = await _open(data, current, active);
      final export = DocumentExportSource(
        bloc,
        bloc.state as DocumentLoaded,
        const ImageExportOptions(
          x: 999,
          y: 999,
          width: 500,
          height: 300,
          scale: 4,
        ),
      );
      final single = export.pdfPages(first, all: false).single.options;
      expect(
        (single.x, single.y, single.width, single.height),
        (-45, 50, 100, 200),
      );
      final entries = export.pdfPages(first, all: true);
      expect(entries.map((e) => e.page), [current, other]);
      final scaled = entries.last.options;
      expect(
        (scaled.x, scaled.y, scaled.width, scaled.height),
        (100, 400, 200, 400),
      );
      final output = await buildExport(export, entries, .pdf);
      final pdf = await PdfDocument.openData(output.bytes);
      addTearDown(pdf.dispose);
      expect(pdf.pages.map((p) => (p.width, p.height)), [
        (75, 150),
        (150, 300),
      ]);
      expect((await pdf.pages.first.loadText())!.fullText, contains('first'));
      expect((await pdf.pages.last.loadText())!.fullText, contains('second'));
    },
  );

  test('batch scopes use unsaved active content and render other pages without navigation', () async {
    final (first, currentId) = NoteData(Archive())
        .setPage(_page(0xffff0000), 'Studies');
    final (document, otherId) = first.setPage(_page(0x800000ff), 'Cover');
    final active = _page(0xff00ff00, width: 40);
    final bloc = await _open(document, currentId, active);
    final controller = bloc.editorController;
    final viewport = controller.rendererCubit.state.cameraViewport;
    final state = bloc.state as DocumentLoaded;
    final source = DocumentExportSource(
      bloc,
      state,
      const ImageExportOptions(width: 100, height: 100),
    );
    final allPages = await source.items(.allPages);
    expect(allPages.map((e) => e.page), [currentId, otherId]);
    expect(allPages.map((e) => e.options.width), [40, 20]);
    expect((await source.items(.allAreas)).map((e) => e.options.width), [
      40,
      20,
    ]);
    expect((await source.items(.pageAreas)).single.page, currentId);
    final cover = allPages.last;
    cover.options = cover.options.copyWith(
      renderBackground: false,
      padding: const ExportPadding(left: 2),
    );

    Pdfrx.cacheDirectoryPath = '.';
    configurePdfrxPlus();
    await pdfrxFlutterInitialize();
    await initializePdfrxPlus();
    for (final mode in [PdfExportMode.vector, PdfExportMode.raster]) {
      final output = await buildExport(source, allPages, .pdf, pdfMode: mode);
      final pdf = await PdfDocument.openData(output.bytes);
      try {
        expect(pdf.pages.map((page) => page.width), [30, 16.5]);
        final objects = await pdf.pages.first.loadPageObjects();
        expect(objects.single.type, mode == .vector ? 2 : 3);
        final image = (await pdf.pages.first.render())!;
        try {
          expect(image.pixels[(image.width * 4 + 4) * 4 + 1], greaterThan(240));
        } finally {
          image.dispose();
        }
      } finally {
        await pdf.dispose();
      }
    }

    final exported = await buildExport(source, allPages, .png);
    final archive = ZipDecoder().decodeBytes(exported.bytes);
    expect(archive.files.map((file) => file.name), [
      'Studies.png',
      'Cover.png',
    ]);
    final activePng = img.decodePng(archive.files.first.content)!;
    expect(activePng.getPixel(10, 10).g, 255);
    expect(activePng.getPixel(10, 10).r, 0);
    final otherPng = img.decodePng(archive.files.last.content)!;
    expect(otherPng.getPixel(10, 10).b, 255);
    expect(otherPng.getPixel(10, 10).g, 0);
    expect(otherPng.getPixel(10, 10).a, 128);
    expect(otherPng.getPixel(0, 0).a, 0);
    final webp = await buildExport(source, allPages, .webp);
    final webpFiles = ZipDecoder().decodeBytes(webp.bytes).files;
    for (final (index, png) in [activePng, otherPng].indexed) {
      final decoded = img.decodeWebP(webpFiles[index].content)!;
      expect((decoded.width, decoded.height), (png.width, png.height));
      expect(
        decoded.getBytes(order: img.ChannelOrder.rgba),
        png.getBytes(order: img.ChannelOrder.rgba),
      );
    }
    final svg = await source.renderSvg(allPages.last);
    expect(svg, contains('#0000ff'));
    expect(svg, isNot(contains('#00ff00')));
    expect(controller.rendererCubit.state.cameraViewport, same(viewport));
    expect((bloc.state as DocumentLoaded).pageName, currentId);
    expect((bloc.state as DocumentLoaded).page, active);
    expect(controller.transformCubit.state.position, Offset.zero);
  });
}
