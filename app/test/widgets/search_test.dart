import 'dart:math';
import 'dart:ui';

import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/editor_session.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/helpers/point.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/widgets/search.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Controller extends Mock implements EditorController {}

class _Renderers extends Mock implements RendererCubit {}

class _Session extends Mock implements EditorSessionCubit {}

void main() {
  test('search positions labels below the palette at the target page zoom and angle', () {
    final controller = _Controller();
    final transform = TransformCubit(1)
      ..teleport(const Offset(90, 40), 2, pi / 6);
    addTearDown(transform.close);
    final renderers = _Renderers();
    final session = _Session();
    when(() => controller.transformCubit).thenReturn(transform);
    when(() => controller.rendererCubit).thenReturn(renderers);
    when(() => controller.editorSessionCubit).thenReturn(session);
    when(() => session.cameraForPage('other'))
        .thenReturn(const PersistedCameraState(zoom: 0.5, rotation: -pi / 2));
    when(() => session.cameraForPage('far'))
        .thenReturn(const PersistedCameraState(zoom: 0.01));
    when(() => session.cameraForPage('near'))
        .thenReturn(const PersistedCameraState(zoom: 20));
    when(() => renderers.state).thenReturn(
      const RendererRuntimeState(
        cameraViewport: CameraViewport.unbaked(viewportSize: Size(800, 600)),
      ),
    );
    const position = Point<double>(100, 20);
    final label = MarkdownElement(position: position, text: 'test');
    for (final (page, camera) in [
      ('current', transform.state),
      ('other', const CameraTransform(1, Offset.zero, 0.5, -pi / 2)),
      ('far', const CameraTransform(1, Offset.zero, kMinZoom)),
      ('near', const CameraTransform(1, Offset.zero, kMaxZoom)),
    ]) {
      final result = ElementResult(label.text, page, position, label);
      final origin = searchResultPosition(result, controller, 'current')!;
      final screen = camera
          .withPointPosition(origin)
          .globalToLocal(position.toOffset());
      expect(screen, offsetMoreOrLessEquals(const Offset(200, 200)));
    }
    expect(
      searchResultPosition(const PageResult('other'), controller, 'current'),
      isNull,
    );
  });
}
