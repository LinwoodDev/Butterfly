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
    expect(selection.lines.map((line) => line.strokes), [
      [first, crossbar],
      [second, dot],
    ]);
    expect(
      selection.lines.first.bounds,
      first.expandedRect.expandToInclude(crossbar.expandedRect),
    );
    expect(
      selection.lines.last.bounds,
      second.expandedRect.expandToInclude(dot.expandedRect),
    );
  });

  test('a large heading does not absorb smaller rows below it', () {
    final heading = _stroke(0, 0, dy: 80);
    final first = _stroke(0, 200, dy: 10);
    final second = _stroke(0, 220, dy: 10);
    final ink = InkSelection([second, heading, first]);
    expect(ink.lines.map((l) => l.strokes.single), [heading, first, second]);
  });

  test('stroke samples undo the stored rotation but retain shear', () {
    List<double> samples(PenRenderer stroke) =>
        InkSelection([stroke]).lines.single
            .sampleStrokes(pointsPerUnit: 1, maxPoints: 4);
    final transformed = samples(_stroke(1, 2, rotation: 90, shear: .5));
    expect(transformed, samples(_stroke(1, 2, shear: .5)));
    expect(transformed, isNot(samples(_stroke(1, 2))));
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

  test('rasterizes sideways ink upright and keeps document bounds', () async {
    final stroke = _stroke(10, 50, dx: 100, dy: 8, rotation: 90, shear: .25);
    final selection = InkSelection([stroke]);
    expect(selection.bounds, stroke.expandedRect);
    final line = selection.lines.single;
    final raster = await line.rasterize(height: 64, maxWidth: 128);
    expect(raster.width, 128);
    expect(raster.pixels, contains(0));
    // The document stroke is tall. Recognition sees the original wide line.
    expect(line.bounds.height, greaterThan(line.bounds.width));
    final darkColumns = <int>{
      for (var i = 0; i < raster.pixels.length; i++)
        if (raster.pixels[i] < 128) i % raster.width,
    };
    expect(darkColumns.length, greaterThan(100));
    final preview = await selection.preview();
    expect(preview.take(4), [0x89, 0x50, 0x4e, 0x47]);
  });
}
