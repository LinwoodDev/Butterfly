import 'dart:async';
import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';

import 'ink.dart';
import 'model_archive.dart';
import 'runtime.dart';

/// Convert grayscale bytes to the model's normalized NCHW input.
Float32List normalizeInk(Uint8List pixels, HandwritingModel model) {
  final input = Float32List(pixels.length);
  for (var i = 0; i < pixels.length; i++) {
    final pixel = model.invert ? 255 - pixels[i] : pixels[i];
    input[i] = (pixel / 255 - model.mean) / model.std;
  }
  return input;
}

/// Greedy CTC decoding. A blank separates consecutive identical letters.
/// Both [1, time, classes] and [time, 1, classes] have identical flat layouts.
String decodeHandwritingLine(
  ({Float32List data, List<int> shape}) output,
  HandwritingModel model,
) {
  final (:data, :shape) = output;
  final classes = model.vocabulary.length;
  final steps = switch (shape) {
    [1, final t, _] || [final t, 1, _] || [final t, _] => t,
    _ => 0,
  };
  if (steps <= 0 ||
      steps > model.maxWidth ||
      shape.last != classes ||
      data.length != steps * classes) {
    throw const FormatException('Unexpected CTC output dimensions');
  }
  final text = StringBuffer();
  var previous = model.blankIndex;
  for (var offset = 0; offset < data.length; offset += classes) {
    var best = 0;
    for (var i = 0; i < classes; i++) {
      final score = data[offset + i];
      if (!score.isFinite) throw const FormatException('Invalid CTC score');
      if (score > data[offset + best]) best = i;
    }
    if (best != model.blankIndex && best != previous) {
      text.write(model.vocabulary[best]);
    }
    previous = best;
  }
  return text.toString().trim();
}

Future<String> recognizeHandwriting(
  InkSelection ink,
  LoadedModel model, {
  bool Function()? cancelled,
}) async {
  // One minute for the entire selection, including session initialization.
  final elapsed = Stopwatch()..start();
  Duration remaining() {
    final time = const Duration(minutes: 1) - elapsed.elapsed;
    if (time <= Duration.zero) throw TimeoutException('Recognition timed out');
    return time;
  }

  final (:weights, profile: config) = model;
  if (ink.lines.isEmpty || cancelled?.call() == true) return '';
  final runtime = await openRecognitionRuntime(config.format, weights);
  try {
    final lines = <String>[];
    var charactersLeft = 1024 * 1024;
    for (final line in ink.lines) {
      if (cancelled?.call() == true) return '';
      remaining();
      final Float32List input;
      final List<int> shape;
      switch (config.profile) {
        case 'ctc-strokes-v1':
          input = line.sampleStrokes(
            pointsPerUnit: config.pointsPerUnit,
            maxPoints: config.maxWidth,
          );
          shape = [input.length ~/ 3, 1, 3];
        case 'ctc-line-v1':
          final image = await line
              .rasterize(
                height: config.height,
                maxWidth: config.maxWidth,
                widthMultiple: config.widthMultiple,
              )
              .timeout(remaining());
          input = normalizeInk(image.pixels, config);
          shape = [1, 1, config.height, image.width];
        default:
          throw const FormatException('Unsupported handwriting profile');
      }
      if (cancelled?.call() == true) return '';
      final timeout = remaining();
      final scores = await runtime.run(input, shape).timeout(timeout);
      final text = decodeHandwritingLine(scores, config);
      charactersLeft -= text.length + 1;
      if (charactersLeft < 0) {
        throw const FormatException('Recognition result too large');
      }
      lines.add(text);
      remaining();
    }
    return lines.join('\n').trim();
  } finally {
    await runtime.close();
  }
}
