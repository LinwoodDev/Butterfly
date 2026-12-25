import 'dart:math';

import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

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

  test('navigation respects both zoom limits when Infinite Zoom changes', () {
    final settings = MockSettingsCubit();
    final cubit = TransformCubit(1, settings: settings);
    addTearDown(cubit.close);

    for (final (requested, extended, standard) in [
      (0.0, kMinInfiniteZoom, kMinZoom),
      (1e15, kMaxInfiniteZoom, kMaxZoom),
    ]) {
      when(() => settings.state)
          .thenReturn(const ButterflySettings(flags: [kInfiniteZoomFlag]));
      cubit.size(requested);
      expect(cubit.state.size, extended);
      cubit.slide(const Offset(100, 0), 0);
      expect(cubit.state.size, extended);
      cubit.teleport(const Offset(20, 30));
      expect(cubit.state.size, extended);

      when(() => settings.state).thenReturn(const ButterflySettings());
      cubit.size(extended);
      expect(cubit.state.size, standard);
      expect(cubit.toolScale(), 1);
      expect(cubit.toolScale(zoomDependent: true), standard);
    }
  });

  test('ignores non-finite zoom levels', () {
    const transform = CameraTransform(1, Offset.zero, 25);
    expect(transform.withSize(double.infinity).size, 25);
  });

  group('CameraTransform friction', () {
    test('a flick has the same screen speed and zoom factor at any scale', () {
      CameraTransform flick(double scale) =>
          CameraTransform(1, Offset.zero, scale).withFriction(
            Offset(100 / scale, 0),
            .1,
            limits: (min: kMinInfiniteZoom, max: kMaxInfiniteZoom),
          );
      final normal = flick(1);
      for (final scale in [1e-6, 1e6]) {
        final result = flick(scale);
        expect(result.size / scale, closeTo(normal.size, 1e-9));
        expect(
          result.friction!.duration,
          closeTo(normal.friction!.duration, 1e-9),
        );
      }
    });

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
