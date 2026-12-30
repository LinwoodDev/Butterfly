import 'dart:math';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show Axis;

void main() {
  group('Dotted strokes', () {
    List<({Path path, Paint paint})> draw(
      double width, {
      double zoom = 1,
      Offset position = Offset.zero,
      PathShape shape = const LineShape(),
      StrokeStyle style = StrokeStyle.dotted,
    }) {
      final canvas = TestRecordingCanvas();
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(0, 0),
          secondPosition: Point(100, shape is LineShape ? 0 : 100),
          property: ShapeProperty(
            shape: shape,
            strokeWidth: width,
            strokeStyle: style,
          ),
        ),
      );
      addTearDown(renderer.dispose);
      renderer.build(
        canvas,
        const Size(100, 100),
        NoteData(Archive()),
        const DocumentPage(),
        const DocumentInfo(),
        CameraTransform(1, position, zoom),
      );
      return [
        for (final call in canvas.invocations)
          if (call.invocation.memberName == #drawPath)
            (
              path: call.invocation.positionalArguments.first as Path,
              paint: call.invocation.positionalArguments.last as Paint,
            ),
      ];
    }

    test('a zero-width dotted line does not affect solid hairlines', () {
      expect(draw(0), isEmpty);
      final solid = draw(0, style: StrokeStyle.solid).single;
      expect(solid.paint.strokeWidth, 0);
      expect(solid.path.computeMetrics().single.length, 100);
    });

    test('long lines only generate dashes for the visible span', () {
      for (final zoom in [1.0, 1e9]) {
        final metrics = draw(
          5 / zoom,
          zoom: zoom,
        ).single.path.computeMetrics().toList();
        expect(metrics, hasLength(7));
        expect(metrics.first.length * zoom, closeTo(5, 1e-4));
      }
    });

    test('panning preserves the dash pattern at both viewport edges', () {
      final path = draw(5, zoom: 5, position: const Offset(63, 0)).single.path;
      final runs = path.computeMetrics().toList();
      expect(runs, hasLength(2));
      for (final (i, run) in runs.indexed) {
        final x = run.getTangentForOffset(0)!.position.dx + 63;
        expect(x, closeTo(60 + 15 * i, 1e-5));
        expect(run.length, closeTo(5, 1e-5));
      }
    });

    test('large closed contours retain the visible dashes', () {
      for (final shape in [
        const RectangleShape(),
        const CircleShape(),
        const TriangleShape(),
      ]) {
        final stroke = draw(
          0.0005,
          zoom: 10000,
          position: const Offset(49.995, 0),
          shape: shape,
        ).last;
        final runs = stroke.path.computeMetrics().toList();
        expect(
          runs.length,
          inInclusiveRange(5, 20),
          reason: shape.runtimeType.toString(),
        );
        expect(runs.every((run) => !run.isClosed), isTrue);
        expect(runs.first.length * 10000, closeTo(5, 0.3));
      }
    });

    test('subpixel dashes use the area of each stroke and its round caps', () {
      final stroke = draw(1e-12, shape: const RectangleShape()).single;
      expect(stroke.path.computeMetrics().single.isClosed, isTrue);
      expect(stroke.paint.color.a, closeTo((1 + pi / 4) / 3, 1 / 255));
    });
  });

  group('Zero Size Shapes', () {
    test('zero-size shape exposes a non-empty selection rectangle', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(10, 10),
          secondPosition: const Point(10, 10),
        ),
      );

      expect(renderer.rect.isEmpty, isTrue);
      expect(renderer.expandedRect.isEmpty, isFalse);
      expect(renderer.expandedRect.center, const Offset(10, 10));
    });

    test('zero-size shape is hit by rectangle selection', () {
      final hitCalculator = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(10, 10),
          secondPosition: const Point(10, 10),
        ),
      ).getHitCalculator();

      expect(
        hitCalculator.hitPolygon((const Rect.fromLTWH(9, 9, 2, 2)).toPolygon()),
        isTrue,
      );
      expect(
        hitCalculator.hitPolygon(
          (const Rect.fromLTWH(11, 11, 2, 2)).toPolygon(),
        ),
        isFalse,
      );
    });

    test('zero-size shape is hit by lasso selection', () {
      final hitCalculator = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(10, 10),
          secondPosition: const Point(10, 10),
          property: const ShapeProperty(shape: LineShape()),
        ),
      ).getHitCalculator();

      expect(
        hitCalculator.hitPolygon(const [
          Offset(9, 9),
          Offset(11, 9),
          Offset(11, 11),
          Offset(9, 11),
        ]),
        isTrue,
      );
      expect(
        hitCalculator.hitPolygon(const [
          Offset(11, 11),
          Offset(13, 11),
          Offset(13, 13),
          Offset(11, 13),
        ]),
        isFalse,
      );
    });
  });

  group('rotation test', () {
    test('rotation past a quarter turn does not introduce a reflection', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(0, 0),
          secondPosition: const Point(100, 50),
        ),
      );

      for (final rotation in [91.0, 135.0, 180.0, 269.0]) {
        final transformed = renderer.transform(rotation: rotation)!;
        final element = transformed.element;

        expect(transformed.rotation, closeTo(rotation, 1e-9));
        expect(element.secondPosition.x - element.firstPosition.x, 100);
        expect(element.secondPosition.y - element.firstPosition.y, 50);
      }
    });

    test('non-uniform scaling preserves the affine shape of a rotation', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          rotation: 45,
          firstPosition: const Point(0, 0),
          secondPosition: const Point(100, 50),
        ),
      );

      final transformed = renderer.transform(scaleX: 2, scaleY: 1)!;
      final rect = transformed.rect!;
      final horizontal =
          transformed.transformPoint(rect.topRight) -
          transformed.transformPoint(rect.topLeft);
      final vertical =
          transformed.transformPoint(rect.bottomLeft) -
          transformed.transformPoint(rect.topLeft);
      final expectedHorizontal = Offset(200 * cos(pi / 4), 100 * sin(pi / 4));
      final expectedVertical = Offset(-100 * sin(pi / 4), 50 * cos(pi / 4));

      expect(transformed.shear, isNot(0));
      expect(horizontal.dx, closeTo(expectedHorizontal.dx, 1e-9));
      expect(horizontal.dy, closeTo(expectedHorizontal.dy, 1e-9));
      expect(vertical.dx, closeTo(expectedVertical.dx, 1e-9));
      expect(vertical.dy, closeTo(expectedVertical.dy, 1e-9));
    });

    test('horizontal flip keeps signed width without adding a half turn', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(10, 20),
          secondPosition: const Point(110, 70),
        ),
      );

      final transformed = renderer.transform(scaleX: -1)!;
      final element = transformed.element;

      expect(transformed.rotation, closeTo(0, 1e-9));
      expect(
        element.secondPosition.x - element.firstPosition.x,
        closeTo(-100, 1e-9),
      );
      expect(
        element.secondPosition.y - element.firstPosition.y,
        closeTo(50, 1e-9),
      );
    });

    test('flip mirrors the renderer inside the selection bounds', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(120, 210),
          secondPosition: const Point(220, 260),
        ),
      );

      final horizontal = renderer.flip(
        axis: Axis.horizontal,
        selectionRect: const Rect.fromLTWH(100, 200, 200, 100),
      )!;
      final vertical = renderer.flip(
        axis: Axis.vertical,
        selectionRect: const Rect.fromLTWH(100, 200, 200, 100),
      )!;

      expect(horizontal.expandedRect, const Rect.fromLTWH(180, 210, 100, 50));
      expect(vertical.expandedRect, const Rect.fromLTWH(120, 240, 100, 50));
    });

    test('horizontal flip keeps a rotated element in the target bounds', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          rotation: 30,
          firstPosition: const Point(100, 100),
          secondPosition: const Point(200, 150),
        ),
      );
      final originalBounds = renderer.expandedRect;
      final targetBounds = originalBounds.shift(
        Offset(-originalBounds.width, 0),
      );

      final transformed = renderer.transform(
        position: Offset(-originalBounds.width, 0),
        scaleX: -1,
        positionIsBounds: true,
      )!;
      final element = transformed.element;
      final transformedBounds = transformed.expandedRect!;

      expect(transformed.rotation, closeTo(330, 1e-9));
      expect(
        element.secondPosition.x - element.firstPosition.x,
        closeTo(-100, 1e-9),
      );
      expect(transformedBounds.left, closeTo(targetBounds.left, 1e-9));
      expect(transformedBounds.top, closeTo(targetBounds.top, 1e-9));
      expect(transformedBounds.width, closeTo(targetBounds.width, 1e-9));
      expect(transformedBounds.height, closeTo(targetBounds.height, 1e-9));
    });

    test('documents without shear keep the identity default', () {
      final json = ShapeElement().toJson()..remove('shear');

      expect(PadElement.fromJson(json).shear, 0);
    });

    test('negative horizontal scale mirrors the element', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(0, 0),
          secondPosition: const Point(100, 50),
        ),
      );

      final mirrored = renderer.transform(scaleX: -1)!;
      final mirroredElement = mirrored.element;
      expect(
        mirroredElement.firstPosition.x,
        greaterThan(mirroredElement.secondPosition.x),
      );

      final restored = mirrored.transform(scaleX: -1)!;
      final restoredElement = restored.element;
      expect(
        restoredElement.firstPosition.x,
        lessThan(restoredElement.secondPosition.x),
      );
    });

    test('negative scale positions from the original transformed origin', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(10, 0),
          secondPosition: const Point(30, 50),
        ),
      );

      // Mirroring around x = 0 maps the original left edge (10) to -5 and
      // the original right edge (30) to -15 at a scale of -0.5.
      final mirrored = renderer.transform(
        position: const Offset(-15, 0),
        scaleX: -0.5,
      )!;

      expect(mirrored.element.firstPosition.x, closeTo(-5, 1e-9));
      expect(mirrored.element.secondPosition.x, closeTo(-15, 1e-9));
    });

    test('negative vertical scale mirrors a triangle', () {
      final renderer = ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(0, 0),
          secondPosition: const Point(100, 50),
          property: const ShapeProperty(shape: TriangleShape()),
        ),
      );

      final mirrored = renderer.transform(scaleY: -1)!;
      expect(mirrored.rotation, closeTo(0, 1e-9));
      expect(
        mirrored.element.secondPosition.y - mirrored.element.firstPosition.y,
        closeTo(-50, 1e-9),
      );
      final hitCalculator = mirrored.getHitCalculator();
      expect(
        hitCalculator.hitPolygon(
          (const Rect.fromLTWH(10, -48, 10, 8)).toPolygon(),
        ),
        isTrue,
      );
      expect(
        hitCalculator.hitPolygon(
          (const Rect.fromLTWH(10, -10, 10, 8)).toPolygon(),
        ),
        isFalse,
      );

      final restored = mirrored.transform(scaleY: -1)!;
      expect(restored.rotation, closeTo(0, 1e-9));
      expect(
        restored.element.secondPosition.y - restored.element.firstPosition.y,
        closeTo(50, 1e-9),
      );
    });

    test('negative pen scale keeps valid cached bounds', () {
      final renderer = PenRenderer(
        PenElement(points: const [PathPoint(0, 0), PathPoint(100, 50)]),
      );

      final mirrored = renderer.transform(scaleX: -1)!;

      expect(
        mirrored.element.points.last.x - mirrored.element.points.first.x,
        -100,
      );
      expect(mirrored.rect!.isEmpty, isFalse);
    });

    test('rotated pen stroke is hit outside its original bounds', () {
      final renderer = PenRenderer(
        PenElement(
          rotation: 90,
          points: const [PathPoint(10, 0), PathPoint(10, 100)],
        ),
      );
      final point = renderer.transformPoint(const Offset(10, 0));

      expect(point.dx, greaterThan(renderer.rect.right));
      expect(
        renderer.getHitCalculator().hitPolygon(
          Rect.fromCircle(center: point, radius: 2).toPolygon(),
        ),
        isTrue,
      );
    });

    test('rotated shape is hit outside its original bounds', () {
      final hitCalculator = ShapeRenderer(
        ShapeElement(
          rotation: 90,
          firstPosition: const Point(0, 0),
          secondPosition: const Point(10, 100),
        ),
      ).getHitCalculator();

      expect(
        hitCalculator.hitPolygon(
          (const Rect.fromLTWH(50, 49, 2, 2)).toPolygon(),
        ),
        isTrue,
      );
    });

    test('default rotated renderer is hit outside its original bounds', () {
      final hitCalculator = DefaultHitCalculator(
        const Rect.fromLTWH(0, 0, 10, 100),
        pi / 2,
      );

      expect(
        hitCalculator.hitPolygon(
          (const Rect.fromLTWH(50, 49, 2, 2)).toPolygon(),
        ),
        isTrue,
      );
    });
  });

  group('Shape Interaction Tests by HitElementMode', () {
    ShapeRenderer createShape(PathShape shape) {
      return ShapeRenderer(
        ShapeElement(
          firstPosition: const Point(0, 0),
          secondPosition: const Point(100, 105),
          property: ShapeProperty(shape: shape, strokeWidth: 2),
        ),
      );
    }

    final shapesToTest = {
      'Circle': CircleShape(),
      'Rectangle': RectangleShape(),
      'Triangle': TriangleShape(),
      'Line': LineShape(),
    };

    shapesToTest.forEach((shapeName, shapeVariant) {
      group('$shapeName Element Mode Hits', () {
        late HitCalculator calculator;

        setUp(() {
          calculator = createShape(shapeVariant).getHitCalculator();
        });

        test('HitElementMode.none returns false', () {
          final bigRect = const Rect.fromLTWH(-50, -50, 200, 200);
          expect(
            calculator.hitPolygon(
              bigRect.toPolygon(),
              hitElementMode: HitElementMode.none,
            ),
            isFalse,
          );
        });

        test('HitElementMode.full', () {
          final fullyEnclosingRect = const Rect.fromLTWH(-10, -10, 120, 120);
          expect(
            calculator.hitPolygon(
              fullyEnclosingRect.toPolygon(),
              hitElementMode: HitElementMode.full,
            ),
            isTrue,
          );

          final partialRect = const Rect.fromLTWH(50, 50, 100, 100);
          expect(
            calculator.hitPolygon(
              partialRect.toPolygon(),
              hitElementMode: HitElementMode.full,
            ),
            isFalse,
          );
        });

        test('HitElementMode.touchAnywhere', () {
          final partialRect = const Rect.fromLTWH(40, 40, 30, 30);
          expect(
            calculator.hitPolygon(
              partialRect.toPolygon(),
              hitElementMode: HitElementMode.touchAnywhere,
            ),
            isTrue,
          );

          final distantRect = const Rect.fromLTWH(200, 200, 50, 50);
          expect(
            calculator.hitPolygon(
              distantRect.toPolygon(),
              hitElementMode: HitElementMode.touchAnywhere,
            ),
            isFalse,
          );
        });

        test('HitElementMode.touchEdges', () {
          final edgeCrossRect = const Rect.fromLTWH(40, -10, 20, 120);
          expect(
            calculator.hitPolygon(
              edgeCrossRect.toPolygon(),
              hitElementMode: HitElementMode.touchEdges,
            ),
            isTrue,
          );
        });
      });
    });
  });

  group('Lasso / Polygon Interaction Tests', () {
    final shapeElement = ShapeElement(
      firstPosition: const Point(0, 0),
      secondPosition: const Point(100, 100),
      property: const ShapeProperty(shape: RectangleShape(), strokeWidth: 1),
    );

    test('Lasso Full selection contains shape entirely', () {
      final calculator = ShapeRenderer(shapeElement).getHitCalculator();
      final lassoAroundAll = const [
        Offset(-20, -20),
        Offset(120, -20),
        Offset(120, 120),
        Offset(-20, 120),
      ];

      expect(
        calculator.hitPolygon(
          lassoAroundAll,
          hitElementMode: HitElementMode.full,
        ),
        isTrue,
      );
    });

    test('Lasso Partial selection returns false for full but true for TouchAnywhere', () {
      final calculator = ShapeRenderer(shapeElement).getHitCalculator();
      final partialLasso = const [
        Offset(50, 50),
        Offset(120, 50),
        Offset(120, 120),
        Offset(50, 120),
      ];

      expect(
        calculator.hitPolygon(
          partialLasso,
          hitElementMode: HitElementMode.full,
        ),
        isFalse,
      );
      expect(
        calculator.hitPolygon(
          partialLasso,
          hitElementMode: HitElementMode.touchAnywhere,
        ),
        isTrue,
      );
    });
  });
}
