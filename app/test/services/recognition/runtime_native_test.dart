@TestOn('vm')
library;

import 'dart:isolate';
import 'dart:typed_data';

import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/runtime.dart';
import 'package:butterfly/services/recognition/runtime_native.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'onnx_fixture.dart';

class _Store extends Mock implements RecognitionModelStore {}

LoadedModel _strokeModel() {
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

  return (profile: profile, weights: weights);
}

void main() {
  final ink = InkSelection([
    PenRenderer(
      PenElement(
        points: [PathPoint(0, 0), PathPoint(10, 0), PathPoint(10, 10)],
      ),
    ),
  ]);

  test(
    'a stroke profile passes ordered pen movements to the runtime',
    () async {
      final data = _strokeModel();
      final (:profile, :weights) = data;
      validateModelPayload(profile, weights);
      expect(
        () => validateModelPayload(
          profile.copyWith(profile: 'ctc-line-v1'),
          weights,
        ),
        throwsFormatException,
      );
      expect(await recognizeHandwriting(ink, data), 'xy');
    },
  );

  test(
    'one shared session yields to a selection before the next line',
    () async {
      final store = _Store();
      when(() => store.load('id')).thenAnswer((_) async => _strokeModel());
      final first = BackgroundRecognition(store);
      final second = BackgroundRecognition(store);
      addTearDown(first.close);
      addTearDown(second.close);
      await first.prepare('id');
      await second.prepare('id');
      final line = ink.lines.single;
      expect(await first.recognize(line), 'xy');
      expect(await second.recognize(line), 'xy');
      verify(() => store.load('id')).called(1);

      final order = <String>[];
      Future<void> record(String label, Future<String> result) async {
        expect(await result, 'xy');
        order.add(label);
      }

      await Future.wait([
        record('running', first.recognize(line)),
        record('queued', second.recognize(line)),
        record('manual', recognizeHandwriting(ink, _strokeModel())),
      ]);
      expect(order, ['running', 'manual', 'queued']);
      verify(() => store.load('id')).called(1);
    },
  );

  test('cancelling queued work preserves the active session', () async {
    final store = _Store();
    when(() => store.load('id')).thenAnswer((_) async => _strokeModel());
    final active = BackgroundRecognition(store);
    final queued = BackgroundRecognition(store);
    addTearDown(active.close);
    await active.prepare('id');
    final line = ink.lines.single;
    final running = active.recognize(line);
    final cancelled = expectLater(queued.prepare('id'), throwsStateError);
    queued.close();
    expect(await running, 'xy');
    await cancelled;
    expect(await active.recognize(line), 'xy');
    verify(() => store.load('id')).called(1);
  });

  testWidgets('unused weights expire and closed clients can prepare again', (
    tester,
  ) async {
    final store = _Store();
    when(() => store.load('id')).thenAnswer((_) async => _strokeModel());
    final first = BackgroundRecognition(store);
    final second = BackgroundRecognition(store);
    await first.prepare('id');
    await first.prepare('id');
    verify(() => store.load('id')).called(1);
    await tester.pump(const Duration(seconds: 11));
    await second.prepare('id');
    verify(() => store.load('id')).called(1);
    first.close();
    second.close();
    await expectLater(first.recognize(ink.lines.single), throwsStateError);
    await first.prepare('id');
    verify(() => store.load('id')).called(1);
    first.close();
  });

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
