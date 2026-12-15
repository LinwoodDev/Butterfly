import 'dart:math';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/view_painter.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/painting.dart' show Axis;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:image/image.dart' as img;

class MockEditorController extends Mock implements EditorController {}

class MockDocumentLoaded extends Mock implements DocumentLoaded {}

class MockAssetService extends Mock implements AssetService {}

Future<ui.Image> _createImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xFFFF0000), ui.BlendMode.src);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1, 1);
  } finally {
    picture.dispose();
  }
}

Future<ui.Image> _createStripImage() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, 5, 1),
      ui.Paint()..color = const ui.Color(0xFFFF0000),
    )
    ..drawRect(
      const ui.Rect.fromLTWH(5, 0, 5, 1),
      ui.Paint()..color = const ui.Color(0xFF0000FF),
    );
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(10, 1);
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> _render(ImageRenderer renderer) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  ViewPainter(
    NoteData(Archive()),
    const DocumentPage(),
    const DocumentInfo(),
    cameraViewport: CameraViewport.unbaked(
      unbakedElements: [renderer],
      visibleElements: [renderer],
      visibleUnbakedElements: [renderer],
    ),
  ).paint(canvas, const ui.Size(10, 1));
  final picture = recorder.endRecording();
  ui.Image? image;
  try {
    image = await picture.toImage(10, 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return data!.buffer.asUint8List();
  } finally {
    image?.dispose();
    picture.dispose();
  }
}

ui.Color _pixel(Uint8List pixels, int x) {
  final offset = x * 4;
  return ui.Color.fromARGB(
    pixels[offset + 3],
    pixels[offset],
    pixels[offset + 1],
    pixels[offset + 2],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'image previews follow zoom and restore full export resolution',
    () async {
      final assets = AssetService();
      addTearDown(assets.dispose);
      final state = MockDocumentLoaded();
      final controller = MockEditorController();
      final data = NoteData(
        Archive(),
      ).setAsset('photo.png', img.encodePng(img.Image(width: 128, height: 64)));
      when(() => state.assetService).thenReturn(assets);
      when(() => state.data).thenReturn(data);
      final renderer = ImageRenderer(
        ImageElement(source: 'photo.png', width: 128, height: 64),
      );
      addTearDown(renderer.dispose);
      const small = CameraTransform(2, ui.Offset.zero, 0.1);
      await renderer.onVisible(controller, state, small, ui.Size.zero);
      expect(renderer.image!.width, 32);
      await renderer.updateView(
        controller,
        state,
        const CameraTransform(2, ui.Offset.zero, 0.25),
        ui.Size.zero,
      );
      expect(renderer.image!.width, 64);
      await renderer.prepareForExport(
        controller,
        state,
        small,
        ui.Size.zero,
        initialized: true,
      );
      expect(renderer.image!.width, 128);
      await renderer.updateView(controller, state, small, ui.Size.zero);
      expect(renderer.image!.width, 32);
    },
  );

  test('background image finishing after disposal is released', () async {
    final image = await _createImage();
    final loading = Completer<ui.Image?>();
    final assets = MockAssetService();
    final document = NoteData(Archive());
    when(() => assets.getImage('test.png', document))
        .thenAnswer((_) => loading.future);
    final renderer = ImageBackgroundRenderer(
      ImageBackground(source: 'test.png', width: 1, height: 1),
    );
    final transform = TransformCubit(1);
    addTearDown(transform.close);
    final setup = renderer.setup(
      transform,
      document,
      assets,
      const DocumentPage(),
    );
    renderer.dispose();
    loading.complete(image);
    await setup;
    expect(renderer.image, isNull);
    expect(image.debugDisposed, isTrue);
    renderer.dispose();
  });

  for (final action in ['hide', 'dispose', 'asset update']) {
    test('image finishing after $action is released', () async {
      final image = await _createImage();
      final loading = Completer<ui.Image?>();
      final assets = MockAssetService();
      final state = MockDocumentLoaded();
      final controller = MockEditorController();
      final document = NoteData(Archive());
      when(() => state.assetService).thenReturn(assets);
      when(() => state.data).thenReturn(document);
      when(() => assets.getImage('test.png', document))
          .thenAnswer((_) => loading.future);
      final renderer = ImageRenderer(
        ImageElement(source: 'test.png', width: 1, height: 1),
      );
      final visible = renderer.onVisible(
        controller,
        state,
        const CameraTransform(),
        ui.Size.zero,
      );
      switch (action) {
        case 'hide':
          renderer.onHidden(
            controller,
            state,
            const CameraTransform(),
            ui.Size.zero,
          );
        case 'dispose':
          renderer.dispose();
        case 'asset update':
          renderer.onAssetUpdate(
            document,
            assets,
            const DocumentPage(),
            'test.png',
          );
      }
      loading.complete(image);
      await visible;
      expect(renderer.image, isNull);
      expect(image.debugDisposed, isTrue);
      renderer.dispose();
    });
  }

  test(
    'hidden image renderer unloads decoded image outside viewport',
    () async {
      final image = await _createImage();
      final renderer = ImageRenderer(
        ImageElement(source: 'test.png', width: 1, height: 1),
        null,
        image,
      );

      renderer.onHidden(
        MockEditorController(),
        MockDocumentLoaded(),
        const CameraTransform(),
        ui.Size.zero,
      );

      expect(renderer.image, isNull);
      renderer.dispose();
    },
  );

  test('negative image scale keeps mirrored bounds', () {
    final renderer = ImageRenderer(
      ImageElement(source: 'test.png', width: 100, height: 50),
    );

    final mirrored = renderer.transform(scaleX: -1)!;

    expect(mirrored.rotation, 0);
    expect(mirrored.rect, const ui.Rect.fromLTWH(-100, 0, 100, 50));
    expect(
      (mirrored.element.constraints as ScaledElementConstraints).scaleX,
      -1,
    );
  });

  for (final axis in Axis.values) {
    for (final flipWithOperation in [false, true]) {
      test(
        'moving an image after flipping $axis (operation: $flipWithOperation)',
        () {
          final renderer = ImageRenderer(
            ImageElement(source: 'test.png', width: 100, height: 50),
          );
          final bounds = renderer.rect;
          final mirrored = flipWithOperation
              ? renderer.flip(axis: axis, selectionRect: bounds)!
              : renderer.transform(
                  center: bounds.center,
                  scaleX: axis == Axis.horizontal ? -1 : 1,
                  scaleY: axis == Axis.vertical ? -1 : 1,
                )!;
          const delta = ui.Offset(17, 29);
          final moved = mirrored.transform(center: bounds.center + delta)!;

          expect(mirrored.rect, bounds);
          expect(moved.rect, bounds.shift(delta));
          expect(moved.element.constraints, mirrored.element.constraints);
          expect(
            mirrored.transform(position: delta)!.rect,
            bounds.shift(delta),
          );
          expect(
            moved.flip(axis: axis, selectionRect: moved.rect!)!.rect,
            bounds.shift(delta),
          );
        },
      );
    }
  }

  test('flipped rotated image stays in the target bounds', () {
    final renderer = ImageRenderer(
      ImageElement(
        source: 'test.png',
        width: 100,
        height: 50,
        position: const Point(100, 100),
        rotation: 30,
      ),
    );
    final originalBounds = renderer.expandedRect!;
    final targetBounds = originalBounds.shift(
      ui.Offset(-originalBounds.width, 0),
    );

    final mirrored = renderer.transform(
      position: ui.Offset(-originalBounds.width, 0),
      scaleX: -1,
      positionIsBounds: true,
    )!;
    final mirroredBounds = mirrored.expandedRect!;

    expect(mirrored.rotation, closeTo(330, 1e-9));
    expect(mirroredBounds.left, closeTo(targetBounds.left, 1e-9));
    expect(mirroredBounds.top, closeTo(targetBounds.top, 1e-9));
    expect(mirroredBounds.width, closeTo(targetBounds.width, 1e-9));
    expect(mirroredBounds.height, closeTo(targetBounds.height, 1e-9));
  });

  test('negative image scale mirrors pixels', () async {
    final image = await _createStripImage();
    final renderer = ImageRenderer(
      ImageElement(source: 'test.png', width: 10, height: 1),
      null,
      image,
    );
    final mirrored =
        renderer.transform(position: const ui.Offset(10, 0), scaleX: -1)!
            as ImageRenderer;

    final pixels = await _render(mirrored);

    expect(_pixel(pixels, 2), const ui.Color(0xFF0000FF));
    expect(_pixel(pixels, 7), const ui.Color(0xFFFF0000));
    renderer.dispose();
  });
}
