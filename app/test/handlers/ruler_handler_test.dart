import 'dart:ui';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:dart_leap/dart_leap.dart';
import 'package:material_ui/material_ui.dart' show Colors;
import 'package:flutter_test/flutter_test.dart';

class _RulerCanvas extends TestRecordingCanvas {
  final ticks = <double>[];

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) {
    if (ticks.length > 1000) fail('Too many ruler ticks');
    ticks.add(p1.dx);
  }
}

void main() {
  test('ruler ticks remain spaced and visible at extreme zoom', () {
    for (final zoom in [1.0, kMaxZoom, kMaxInfiniteZoom]) {
      final canvas = _RulerCanvas();
      RulerRenderer(RulerTool()).build(
        canvas,
        const Size(1000, 700),
        NoteData(Archive()),
        const DocumentPage(),
        const DocumentInfo(),
        CameraTransform(1, Offset.zero, zoom),
      );
      final step = zoom == 1 ? 50 : 5;
      expect(canvas.ticks, [
        for (var x = -500; x <= 500; x += step) x.toDouble(),
      ]);
    }
  });

  test('ruler bounds follow a rotated viewport', () {
    final handler = RulerHandler(RulerTool());
    const camera = CameraTransform(1, Offset(10, 20), 2, pi / 2);
    final center = camera.globalToLocal(
      handler.getRect(const Size(800, 600), camera).center,
    );
    expect(center.dx, closeTo(400, 1e-7));
    expect(center.dy, closeTo(300, 1e-7));
  });

  test('default ruler pivots around the center of the viewport', () {
    final handler = RulerHandler(RulerTool());

    expect(
      handler.getRect(const Size(800, 600)).center,
      const Offset(400, 300),
    );
  });

  test('transformed ruler pivots around the center of the viewport', () {
    final handler = RulerHandler(RulerTool());
    const transform = CameraTransform(1, Offset(10, 20), 2);

    expect(
      handler.getRect(const Size(800, 600), transform).center,
      const Offset(210, 170),
    );
  });

  test('ruler rotation snaps to horizontal and vertical quarter turns', () {
    expect(snapRulerRotation(4), 0);
    expect(snapRulerRotation(87), 90);
    expect(snapRulerRotation(184), 180);
    expect(snapRulerRotation(273), 270);
    expect(snapRulerRotation(356), 0);
    expect(snapRulerRotation(-3), 0);
  });

  test('ruler rotation keeps angles outside the snap threshold', () {
    expect(snapRulerRotation(6), 6);
    expect(snapRulerRotation(84), 84);
    expect(snapRulerRotation(96), 96);
    expect(snapRulerRotation(-6), 354);
  });

  test('ruler foreground contrasts with its background when unset', () {
    final ruler = RulerTool();

    expect(resolveRulerForegroundColor(ruler, Colors.black), Colors.white);
    expect(resolveRulerForegroundColor(ruler, Colors.white), Colors.black);
    expect(
      resolveRulerForegroundColor(ruler, const Color(0xFF00695C)),
      Colors.white,
    );
    expect(
      resolveRulerForegroundColor(ruler, const Color(0xFFFFF59D)),
      Colors.black,
    );
  });

  test('ruler foreground uses the configured color', () {
    final ruler = RulerTool(foreground: const SRGBColor(0xFF123456));

    expect(
      resolveRulerForegroundColor(ruler, Colors.black),
      const Color(0xFF123456),
    );
  });
}
