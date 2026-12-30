import 'dart:ui';

import 'package:butterfly/renderers/textures/texture.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

void main() {
  test(
    'a single line per group repeats at the group spacing on canvas and SVG',
    () {
      const texture = PatternTexture(
        boxWidth: 2,
        boxXCount: 1,
        boxXSpace: 98,
        boxXStroke: 8,
      );
      const size = Size(350, 200);
      const offset = Offset(20, 0);
      const expected = [80.0, 180.0, 280.0];
      final canvas = TestRecordingCanvas();
      drawPatternTextureOnCanvas(texture, canvas, 0.25, offset, size);
      expect([
        for (final call in canvas.invocations)
          if (call.invocation.memberName == #drawLine)
            (call.invocation.positionalArguments.first as Offset).dx,
      ], expected);
      final xml = XmlDocument();
      drawPatternTextureOnSvg(texture, xml, 0.25, offset, size);
      expect(
        xml
            .findAllElements('line')
            .map((e) => double.parse(e.getAttribute('x1')!)),
        expected,
      );
    },
  );

  test('offscreen group entries and disabled axes are skipped', () {
    const texture = PatternTexture(
      boxWidth: 10,
      boxXCount: 1000000000,
      boxXSpace: 20,
      boxHeight: 0,
      boxYSpace: 100,
    );
    final xml = XmlDocument();
    drawPatternTextureOnSvg(
      texture,
      xml,
      1,
      const Offset(9999999980, 0),
      const Size(60, 200),
    );
    expect(
      xml
          .findAllElements('line')
          .map((e) => double.parse(e.getAttribute('x1')!)),
      [0.0, 10.0, 40.0, 50.0],
    );
  });
}
