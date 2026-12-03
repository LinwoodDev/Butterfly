import 'dart:math';

import 'package:butterfly/cubits/transform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CameraTransform rotation', () {
    test(
      'maps a document point to its screen position after a quarter turn',
      () {
        const transform = CameraTransform(1, Offset(10, 20), 2, pi / 2);
        const documentPoint = Offset(35, 32);
        const screenPoint = Offset(-24, 50);

        final projected = transform.globalToLocal(documentPoint);
        expect(projected.dx, closeTo(screenPoint.dx, 1e-9));
        expect(projected.dy, closeTo(screenPoint.dy, 1e-9));
        final restored = transform.localToGlobal(screenPoint);
        expect(restored.dx, closeTo(documentPoint.dx, 1e-9));
        expect(restored.dy, closeTo(documentPoint.dy, 1e-9));
      },
    );

    test('keeps the gesture focal point fixed while rotating', () {
      const transform = CameraTransform(1, Offset(10, 20), 2, pi / 6);
      const focalPoint = Offset(240, 120);
      final documentPoint = transform.localToGlobal(focalPoint);

      final rotated = transform.withRotation(pi / 2, focalPoint);

      expect(rotated.rotation, closeTo(pi / 2, 1e-9));
      final restored = rotated.localToGlobal(focalPoint);
      expect(restored.dx, closeTo(documentPoint.dx, 1e-9));
      expect(restored.dy, closeTo(documentPoint.dy, 1e-9));
    });

    test('keeps the gesture focal point fixed while zooming', () {
      const transform = CameraTransform(1, Offset(10, 20), 2, pi / 4);
      const focalPoint = Offset(240, 120);
      final documentPoint = transform.localToGlobal(focalPoint);

      final zoomed = transform.withSize(4, focalPoint);

      expect(zoomed.size, 4);
      final restored = zoomed.localToGlobal(focalPoint);
      expect(restored.dx, closeTo(documentPoint.dx, 1e-9));
      expect(restored.dy, closeTo(documentPoint.dy, 1e-9));
    });

    test('uses all four corners for a rotated viewport', () {
      const transform = CameraTransform(1, Offset.zero, 1, pi / 4);
      const viewport = Rect.fromLTWH(0, 0, 100, 50);
      final bounds = transform.localToGlobalRect(viewport);
      expect(bounds.left, closeTo(0, 1e-9));
      expect(bounds.top, closeTo(-70.710678119, 1e-9));
      expect(bounds.right, closeTo(106.066017178, 1e-9));
      expect(bounds.bottom, closeTo(35.355339059, 1e-9));
    });
  });

  group('CameraTransform friction', () {
    test('starts the animation at the current position and size', () {
      const transform = CameraTransform(1, Offset(10, 20), 2);

      final sliding = transform.withFriction(const Offset(100, -50), 2);
      final friction = sliding.friction!;
      final animationStart = sliding.withFrictionless(
        friction.beginOffset,
        friction.beginSize,
      );

      expect(animationStart.position, transform.position);
      expect(animationStart.size, transform.size);
    });
  });
}
