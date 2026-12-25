import 'dart:ui' as ui;

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly_api/butterfly_text.dart' as text;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Controller extends Mock implements EditorController {}

class _State extends Mock implements DocumentLoaded {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TextRenderer renderer;
  late _Controller controller;
  late _State state;
  const transform = CameraTransform();
  const size = ui.Size.zero;

  setUp(() {
    renderer = TextRenderer(
      TextElement(
        area: const text.TextArea(
          paragraph: text.TextParagraph(
            textSpans: [
              text.MathTextSpan(text: 'x'),
              text.MathTextSpan(text: 'y'),
            ],
          ),
        ),
      ),
    );
    addTearDown(renderer.dispose);
    controller = _Controller();
    state = _State();
    when(() => state.data).thenReturn(DocumentDefaults.createDocument());
  });

  void onRasterized(void Function(ui.Image) callback) {
    final previous = ui.Image.onCreate;
    ui.Image.onCreate = (image) {
      previous?.call(image);
      callback(image);
    };
    addTearDown(() => ui.Image.onCreate = previous);
  }

  test('zooming out preserves the document size of a formula', () async {
    const far = CameraTransform(1, ui.Offset.zero, kMinInfiniteZoom);
    await renderer.onVisible(controller, state, far, size);
    final bounds = renderer.rect;
    renderer.onHidden(controller, state, far, size);
    await renderer.onVisible(controller, state, transform, size);
    expect(bounds, renderer.rect);
  });

  for (final dispose in [false, true]) {
    test(
      'late LaTeX raster is released on ${dispose ? 'dispose' : 'hide'}',
      () async {
        final images = <ui.Image>[];
        onRasterized((image) {
          images.add(image);
          if (images.length != 2) return;
          if (dispose) {
            renderer.dispose();
          } else {
            renderer.onHidden(controller, state, transform, size);
          }
        });

        await renderer.onVisible(controller, state, transform, size);

        expect(images, hasLength(2));
        expect(
          images.map((image) => image.debugDisposed),
          everyElement(isTrue),
        );
        expect(renderer.span, isNull);
      },
    );
  }

  test(
    'a newer LaTeX pass releases the old raster and finishes layout',
    () async {
      final images = <ui.Image>[];
      Future<void>? update;
      onRasterized((image) {
        images.add(image);
        if (images.length == 1) {
          update = renderer.updateView(controller, state, transform, size);
        }
      });

      await renderer.onVisible(controller, state, transform, size);
      await update;

      expect(images, hasLength(3));
      expect(images.first.debugDisposed, isTrue);
      final current = images.skip(1);
      expect(
        current.map((image) => image.debugDisposed),
        everyElement(isFalse),
      );
      expect(renderer.span, isNotNull);
      renderer.onHidden(controller, state, transform, size);
      expect(current.map((image) => image.debugDisposed), everyElement(isTrue));
    },
  );
}
