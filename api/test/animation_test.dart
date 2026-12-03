import 'dart:math';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:test/test.dart';

void main() {
  group('AnimationTrack interpolation', () {
    final track = AnimationTrack(
      keys: const {
        10: AnimationKey(
          cameraPosition: Point(10, 20),
          cameraZoom: 2,
          cameraRotation: pi * 0.75,
        ),
        20: AnimationKey(
          cameraPosition: Point(30, 40),
          cameraZoom: 4,
          cameraRotation: -pi * 0.75,
        ),
      },
    );

    test('uses the first key before the animation reaches it', () {
      expect(track.interpolateCameraPosition(0), const Point<double>(10, 20));
      expect(track.interpolateCameraZoom(0), 2);
      expect(track.interpolateCameraRotation(0), closeTo(pi * 0.75, 0.0001));
    });

    test(
      'interpolates by frame and crosses the angle seam by the short arc',
      () {
        expect(
          track.interpolateCameraPosition(12),
          const Point<double>(14, 24),
        );
        expect(track.interpolateCameraZoom(12), closeTo(2.4, 0.0001));
        expect(track.interpolateCameraRotation(12), closeTo(0.85 * pi, 0.0001));
        expect(
          track.interpolateCameraRotation(18),
          closeTo(-0.85 * pi, 0.0001),
        );
      },
    );

    test('uses the last key after the final key', () {
      expect(track.interpolateCameraPosition(30), const Point<double>(30, 40));
      expect(track.interpolateCameraZoom(30), 4);
      expect(track.interpolateCameraRotation(30), closeTo(-pi * 0.75, 0.0001));
    });

    test('a zoom-only key does not interrupt position or define rotation', () {
      const sparse = AnimationTrack(
        keys: {
          20: AnimationKey(cameraPosition: Point(30, 40)),
          12: AnimationKey(cameraZoom: 3),
          10: AnimationKey(cameraPosition: Point(10, 20)),
        },
      );

      expect(sparse.interpolateCameraPosition(12), const Point<double>(14, 24));
      expect(sparse.interpolateCameraZoom(18), 3);
      expect(sparse.interpolateCameraRotation(12), isNull);
    });
  });
}
