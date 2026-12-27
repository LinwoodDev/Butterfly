import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:onnx_runtime_dart/onnx_runtime_dart.dart';

import 'runtime.dart';

typedef _Line = (Float32List, List<int>);
typedef _Scores = ({Float32List data, List<int> shape});

/// Keep the parsed graph in one worker for the whole selection. The pure Dart
/// interpreter avoids shipping a native library for every CPU architecture.
Future<RecognitionRuntime> openRuntime(Uint8List weights) async {
  final replies = ReceivePort();
  Isolate? worker;
  try {
    worker = await Isolate.spawn(
      _recognize,
      (replies.sendPort, TransferableTypedData.fromList([weights])),
      onError: replies.sendPort,
      onExit: replies.sendPort,
      debugName: 'Handwriting recognition',
    );
    final responses = StreamIterator<dynamic>(replies);
    final requests = await _receive<SendPort>(responses);
    return _NativeRuntime(worker, requests, responses);
  } catch (_) {
    worker?.kill(priority: Isolate.immediate);
    replies.close();
    rethrow;
  }
}

Future<T> _receive<T>(StreamIterator<dynamic> responses) async {
  // A malformed graph can contain an unbounded loop. The caller closes the
  // worker in a finally block if an individual line times out.
  if (await responses.moveNext().timeout(const Duration(minutes: 1))) {
    final response = responses.current;
    if (response is T) return response;
    if (response case [final String error, final String stack]) {
      throw RemoteError(error, stack);
    }
  }
  throw StateError('The recognition worker exited before finishing');
}

class _NativeRuntime implements RecognitionRuntime {
  final Isolate _worker;
  final SendPort _requests;
  final StreamIterator<dynamic> _responses;

  _NativeRuntime(this._worker, this._requests, this._responses);

  @override
  Future<_Scores> run(Float32List input, List<int> shape) {
    _requests.send((input, shape));
    return _receive<_Scores>(_responses);
  }

  @override
  Future<void> close() {
    _worker.kill(priority: Isolate.immediate);
    return _responses.cancel();
  }
}

void _recognize((SendPort, TransferableTypedData) request) {
  final (reply, weights) = request;
  final model = OnnxModel.fromBytes(weights.materialize().asUint8List());
  final input = model.inputSpecs.single;
  final output = model.outputNames.single;
  if (input.elemType != 1 ||
      (input.shape.length != 4 && input.shape.length != 3)) {
    throw const FormatException('Expected a float32 line or stroke input');
  }
  final requests = ReceivePort();
  reply.send(requests.sendPort);
  requests.cast<_Line>().listen((line) {
    final (values, shape) = line;
    if (shape.length != input.shape.length ||
        shape.fold(1, (size, d) => size * d) != values.length) {
      throw const FormatException('Unexpected ONNX input size');
    }
    for (var i = 0; i < shape.length; i++) {
      if (input.shape[i] > 0 && input.shape[i] != shape[i]) {
        throw const FormatException('Unexpected ONNX input dimensions');
      }
    }
    final result = model.run(
      {input.name: Tensor.float(values, shape)},
      [output],
    )[output]!;
    if (!result.isFloat || result.length > maxScoreCount) {
      throw const FormatException('Invalid or oversized ONNX output');
    }
    reply.send((data: result.asFloatList(), shape: result.shape));
  });
}
