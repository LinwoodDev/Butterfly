import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';

import 'onnx_validation.dart';
import 'runtime_native.dart'
    if (dart.library.js_interop) 'runtime_web.dart'
    as onnx;

export 'onnx_validation.dart' show maxScoreCount;

typedef _Backend = ({
  void Function(HandwritingModel, Uint8List) validate,
  Future<RecognitionRuntime> Function(Uint8List) open,
});

// A file selects an implementation shipped with Butterfly. It cannot provide
// its own runtime, preprocessing code or operator libraries.
const _runtimes = <String, _Backend>{
  'onnx': (validate: validateOnnx, open: onnx.openRuntime),
};

bool supportsModelFormat(String format) => _runtimes.containsKey(format);

_Backend _backend(String format) =>
    _runtimes[format] ??
    (throw FormatException('Unsupported model format: $format'));

void validateModelPayload(HandwritingModel config, Uint8List weights) =>
    _backend(config.format).validate(config, weights);

Future<RecognitionRuntime> openRecognitionRuntime(
  String format,
  Uint8List weights,
) => _backend(format).open(weights);

/// One session per recognition request, shared by all lines of the selection.
abstract interface class RecognitionRuntime {
  Future<({Float32List data, List<int> shape})> run(
    Float32List input,
    List<int> shape,
  );

  Future<void> close();
}
