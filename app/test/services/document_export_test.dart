import 'dart:math';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

DocumentPage _page(int color, {double width = 20}) => DocumentPage(
  layers: [
    DocumentLayer(
      id: 'layer',
      content: [
        ShapeElement(
          id: 'shape',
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
    ),
  ],
  areas: [
    Area(name: 'Region', width: width, height: 20, position: const Point(0, 0)),
  ],
);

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

  test('batch scopes use unsaved active content and render other pages without navigation', () async {
    SharedPreferences.setMockInitialValues({'autosave': false});
    final settings = SettingsCubit(await SharedPreferences.getInstance());
    final fileSystem = MockButterflyFileSystem(settingsCubit: settings);
    final window = WindowCubit(fullScreen: false),
        transform = TransformCubit(1);
    final assets = AssetService();
    final (first, currentId) = NoteData(Archive())
        .setPage(_page(0xffff0000), 'Studies');
    final (document, otherId) = first.setPage(_page(0x800000ff), 'Cover');
    final active = _page(0xff00ff00, width: 40);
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
