import 'dart:typed_data';
import 'dart:ui';

import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:flutter_test/flutter_test.dart';

PenRenderer _stroke(
  double x,
  double y, {
  double dx = 0,
  double dy = 20,
  double rotation = 0,
  double shear = 0,
  SRGBColor color = SRGBColor.black,
}) => PenRenderer(
  PenElement(
    rotation: rotation,
    shear: shear,
    property: PenProperty(
      strokeWidth: 2,
      thinning: 0,
      paint: ElementPaint.solid(color: color),
    ),
    points: [
      PathPoint(x, y),
      if (dx != 0 || dy != 0) PathPoint(x + dx, y + dy),
    ],
  ),
);

void main() {
  test('thin strokes survive downscaling for recognition', () async {
    final line = InkSelection([_stroke(1, 2, dy: 800)]).lines.single;
    final image = await line.rasterize(height: 64, maxWidth: 512);
    final center = image.pixels.skip(32 * image.width).take(image.width);
    expect(center.any((pixel) => pixel < 64), isTrue);
  });

  test('empty strokes do not affect the selection', () {
    final selection = InkSelection([PenRenderer(PenElement())]);
    expect(selection.strokes, isEmpty);
    expect(selection.bounds, Rect.zero);
    expect(selection.lines, isEmpty);
  });

  test('groups by position and retains late dots and crossbars', () {
    final first = _stroke(10, 20);
    final second = _stroke(10, 60);
    final dot = _stroke(10, 53, dy: 0);
    final crossbar = _stroke(5, 28, dx: 10, dy: 0);
    final selection = InkSelection([second, first, dot, crossbar]);
    expect(selection.lines, hasLength(2));
    expect(
      selection.lines.first.bounds,
      first.expandedRect.expandToInclude(crossbar.expandedRect),
    );
    expect(
      selection.lines.last.bounds,
      second.expandedRect.expandToInclude(dot.expandedRect),
    );
  });

  test(
    'stroke features keep drawing order, mark pen lifts and include dots',
    () {
      final line = InkSelection([_stroke(10, 10), _stroke(20, 5, dy: 0)])
          .lines
          .single;
      final samples = line.sampleStrokes(pointsPerUnit: 2, maxPoints: 4);
      // The dot is above the body but was drawn last. Height is 25 units.
      expect(
        samples,
        Float32List.fromList([0, 0, 1, 0, .4, 0, 0, .4, 0, .4, -1, 1]),
      );
      expect(
        () => line.sampleStrokes(pointsPerUnit: 2, maxPoints: 3),
        throwsFormatException,
      );
    },
  );

  test('samples at equal arc lengths, skipping repeated points', () {
    final line = InkSelection([
      PenRenderer(
        PenElement(
          points: const [
            PathPoint(0, 0),
            PathPoint(0, 0),
            PathPoint(3, 0),
            PathPoint(10, 0),
            PathPoint(10, 10),
            PathPoint(10, 10),
          ],
        ),
      ),
    ]).lines.single;
    expect(line.sampleStrokes(pointsPerUnit: 1, maxPoints: 3), [
      0,
      0,
      1,
      1,
      0,
      0,
      0,
      1,
      0,
    ]);
  });

  test('stroke samples use transformed points and handle horizontal ink', () {
    final flat = InkSelection([_stroke(1, 2, dx: 20, dy: 0)]).lines.single;
    expect(flat.sampleStrokes(pointsPerUnit: 1, maxPoints: 2), [
      0,
      0,
      1,
      1,
      0,
      0,
    ]);
    final transformed = InkSelection([_stroke(1, 2, rotation: 90, shear: .5)])
        .lines
        .single;
    final samples = transformed.sampleStrokes(pointsPerUnit: 1, maxPoints: 4);
    expect(samples.length, 12);
    expect(samples[3], closeTo(-2 / 3, 1e-6));
    expect(samples[4], closeTo(1 / 3, 1e-6));
  });

  test(
    'normalizes pen color and position, aligns width and leaves margins',
    () async {
      final line = InkSelection([_stroke(1, 2, dx: 50)]).lines.single;
      final whiteLine = InkSelection([
        _stroke(1e8, -1e8, dx: 50, color: const SRGBColor(0xffffffff)),
      ]).lines.single;
      final a = await line.rasterize(
        height: 64,
        maxWidth: 512,
        widthMultiple: 4,
      );
      final b = await whiteLine.rasterize(
        height: 64,
        maxWidth: 512,
        widthMultiple: 4,
      );
      expect(a.width % 4, 0);
      expect(a.pixels.length, 64 * a.width);
      expect(a.pixels, b.pixels);
      expect(a.pixels.take(a.width), everyElement(255));
      expect(a.pixels.skip(63 * a.width), everyElement(255));
      expect(a.pixels, contains(0));
    },
  );

  test('respects rotated and sheared geometry and caps wide lines', () async {
    final stroke = _stroke(10, 50, dy: 100, rotation: 90, shear: .25);
    final selection = InkSelection([stroke]);
    expect(selection.bounds, stroke.expandedRect);
    final line = selection.lines.single;
    final raster = await line.rasterize(height: 64, maxWidth: 128);
    expect(raster.width, 128);
    expect(raster.pixels, contains(0));
    // A rotated vertical stroke spans most of the output width.
    final darkColumns = <int>{
      for (var i = 0; i < raster.pixels.length; i++)
        if (raster.pixels[i] < 128) i % raster.width,
    };
    expect(darkColumns.length, greaterThan(100));
    final preview = await selection.preview();
    expect(preview.take(4), [0x89, 0x50, 0x4e, 0x47]);
  });
}
