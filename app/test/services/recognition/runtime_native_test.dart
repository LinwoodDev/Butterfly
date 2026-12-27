@TestOn('vm')
library;

import 'dart:isolate';
import 'dart:typed_data';

import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/runtime.dart';
import 'package:butterfly/services/recognition/runtime_native.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'onnx_fixture.dart';

void main() {
  test(
    'a stroke profile passes ordered pen movements to the runtime',
    () async {
      // An identity graph treats dx, dy and pen-down as the three CTC scores.
      final model = ModelProto.fromBuffer(flattenModel());
      final graph = model.graph;
      graph.node.single
        ..opType = 'Identity'
        ..attribute.clear();
      final dims = graph.input.single.type.tensorType.shape.dim;
      dims[0] = dims.removeLast();
      dims[2].dimValue = dims[1].dimValue * 3;
      graph.output.single.type = graph.input.single.type;
      const profile = HandwritingModel(
        profile: 'ctc-strokes-v1',
        height: 1,
        maxWidth: 256,
        vocabulary: ['x', 'y', ''],
        blankIndex: 2,
      );
      final weights = model.writeToBuffer();
      validateModelPayload(profile, weights);
      expect(
        () => validateModelPayload(
          profile.copyWith(profile: 'ctc-line-v1'),
          weights,
        ),
        throwsFormatException,
      );
      final data = (profile: profile, weights: weights);
      final ink = InkSelection([
        PenRenderer(
          PenElement(
            points: [PathPoint(0, 0), PathPoint(10, 0), PathPoint(10, 10)],
          ),
        ),
      ]);
      expect(await recognizeHandwriting(ink, data), 'xy');
    },
  );

  test('runs different line widths in a single session', () async {
    final runtime = await openRuntime(flattenModel());
    addTearDown(runtime.close);
    for (final width in [3, 5]) {
      final pixels = Float32List.fromList(
        List.generate(width * 2, (i) => i / 2),
      );
      final result = await runtime.run(pixels, [1, 1, 2, width]);
      expect(result.shape, [2, width]);
      expect(result.data, pixels);
    }
  });

  test('reports invalid weights during worker startup', () async {
    await expectLater(openRuntime(Uint8List(3)), throwsA(isA<RemoteError>()));
  });

  test('reports incompatible input shapes during inference', () async {
    final runtime = await openRuntime(flattenModel());
    addTearDown(runtime.close);
    await expectLater(
      runtime.run(Float32List(9), [1, 1, 3, 3]),
      throwsA(isA<RemoteError>()),
    );
  });
}
