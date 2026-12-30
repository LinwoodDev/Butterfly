import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/embed/view_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('embed view states round-trip within the selected zoom limits', () {
    const extended = (min: kMinInfiniteZoom, max: kMaxInfiniteZoom);
    for (final zoom in [kMinInfiniteZoom, 0.01, 1.0, 20.0, kMaxInfiniteZoom]) {
      final camera = CameraTransform(1, const Offset(12, -9), zoom, 0.25);
      final standard = EmbedViewState.fromTransform(camera).toJson();
      expect(
        EmbedViewState.tryParse(standard)?.zoom,
        zoom.clamp(kMinZoom, kMaxZoom),
      );
      final view = EmbedViewState.fromTransform(
        camera,
        zoomLimits: extended,
      ).toJson();
      expect(EmbedViewState.tryParse(view, zoomLimits: extended)?.toJson(), {
        'x': 12.0,
        'y': -9.0,
        'zoom': zoom,
        'rotation': 0.25,
      });
      if (zoom < kMinZoom || zoom > kMaxZoom) {
        expect(EmbedViewState.tryParse(view), isNull);
      }
    }
  });
}
