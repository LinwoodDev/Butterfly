import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockEditorController extends Mock implements EditorController {}

class _Context extends Mock implements EventContext {}

class _Bloc extends Mock implements DocumentBloc {}

class _ToolCubit extends Mock implements ToolCubit {}

void main() {
  late MockEditorController cubit;

  setUp(() {
    cubit = MockEditorController();
    final camera = TransformCubit(1);
    when(() => cubit.transformCubit).thenReturn(camera);
    addTearDown(camera.close);
  });

  setUpAll(() => registerFallbackValue(Offset.zero));

  for (final (width, height, ratio, expected) in const [
    (100.0, 0.0, 0.0, Point(110.0, 120.0)),
    (0.0, 100.0, 0.0, Point(110.0, 120.0)),
    (0.0, 0.0, 3.0, Point(100.0, 50.0)),
    (0.0, 0.0, 0.5, Point(70.0, 140.0)),
    (100.0, 0.0, 2.0, Point(110.0, 70.0)),
    (0.0, 100.0, 2.0, Point(210.0, 120.0)),
  ]) {
    test(
      'constrained size ($width, $height) with ratio $ratio serializes at the expected dimensions',
      () {
        final handler = ShapeHandler(
          ShapeTool(
            constrainedWidth: width,
            constrainedHeight: height,
            constrainedAspectRatio: ratio,
            constrain: ratio == 0,
          ),
        );
        final context = _Context();
        final bloc = _Bloc();
        final tools = _ToolCubit();
        when(() => context.getEditorController()).thenReturn(cubit);
        when(() => cubit.toolCubit).thenReturn(tools);
        when(() => tools.refreshToolbar(bloc)).thenAnswer((_) async {});
        when(() => context.getCameraTransform())
            .thenReturn(const CameraTransform());
        when(() => context.getToolState())
            .thenReturn(ToolRuntimeState(handler: handler));
        when(() => context.viewportSize).thenReturn(const Size(800, 600));
        when(() => context.getDocumentBloc()).thenReturn(bloc);
        when(() => bloc.isInBounds(any())).thenReturn(true);
        when(() => context.isShiftPressed).thenReturn(false);
        when(() => context.isAltPressed).thenReturn(false);
        when(() => context.refreshForegrounds()).thenAnswer((_) async {});
        handler.onScaleStart(
          ScaleStartDetails(localFocalPoint: const Offset(10, 20)),
          context,
        );
        handler.onScaleUpdate(
          ScaleUpdateDetails(localFocalPoint: const Offset(70, 50)),
          context,
        );
        final element = handler.getTransformed(cubit).single as ShapeElement;
        expect(jsonEncode(element), isNotEmpty);
        expect(element.secondPosition, expected);
      },
    );
  }

  test('snaps line endpoints to 45 degree increments', () {
    const start = Offset(10, 20);
    const cases = [
      (Offset(110, 30), 0.0),
      (Offset(20, 120), pi / 2),
      (Offset(-70, -40), -3 * pi / 4),
    ];

    for (final (end, direction) in cases) {
      final snapped = snapLineEndPosition(start, end);
      expect((snapped - start).direction, closeTo(direction, 1e-10));
      expect(
        (snapped - start).distance,
        closeTo((end - start).distance, 1e-10),
      );
    }
  });

  test('does not create shapes with zero size', () {
    final handler = ShapeHandler(ShapeTool());

    expect(
      handler.transformElements(
        Rect.fromPoints(Offset.zero, Offset.zero),
        '',
        cubit,
      ),
      isEmpty,
    );
  });

  test('still creates horizontal and vertical lines', () {
    final handler = ShapeHandler(
      ShapeTool(property: const ShapeProperty(shape: LineShape())),
    );

    expect(
      handler.transformElements(const Rect.fromLTRB(10, 10, 10, 20), '', cubit),
      isNotEmpty,
    );
    expect(
      handler.transformElements(const Rect.fromLTRB(10, 10, 20, 10), '', cubit),
      isNotEmpty,
    );
  });

  test('triangle creation preserves negative drag dimensions', () {
    final handler = ShapeHandler(
      ShapeTool(property: const ShapeProperty(shape: TriangleShape())),
    );

    final element =
        handler
                .transformElements(
                  const Rect.fromLTRB(100, 80, 10, 20),
                  '',
                  cubit,
                )
                .single
            as ShapeElement;

    expect(element.firstPosition.x, 100);
    expect(element.firstPosition.y, 80);
    expect(element.secondPosition.x, 10);
    expect(element.secondPosition.y, 20);
    expect(element.rotation, 0);
  });
}
