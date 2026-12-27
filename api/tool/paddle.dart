import 'dart:convert';
import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:yaml/yaml.dart';

/// Read the inference configuration exported alongside a PaddleOCR recognizer.
(HandwritingModel, String) packPaddle(Uint8List config) {
  if (config.length > 4 * 1024 * 1024) {
    throw const FormatException('PaddleOCR configuration is too large');
  }
  final yaml = loadYaml(utf8.decode(config));
  final (transforms, post) = switch (yaml) {
    {'PreProcess': {'transform_ops': List ops}, 'PostProcess': Map post} => (
      ops,
      post,
    ),
    _ => throw const FormatException('Expected PaddleOCR inference.yml'),
  };
  final dictionary = post['character_dict'];
  final space = post['use_space_char'] ?? true;
  if (post['name'] != 'CTCLabelDecode' ||
      space is! bool ||
      dictionary is! List ||
      dictionary.isEmpty ||
      dictionary.length > 65535 ||
      dictionary.any((token) => token is! String || token.isEmpty)) {
    throw const FormatException(
      'Expected a PaddleOCR CTC character dictionary',
    );
  }
  final (height, width) = _imageShape(transforms);
  final model = HandwritingModel(
    // Keep repeated tokens. Each position represents a separate output class.
    vocabulary: ['', ...dictionary.cast<String>(), if (space) ' '],
    channels: 3,
    height: height,
    minWidth: width,
    maxWidth: 3200,
  );
  model.validate();
  final name = switch (yaml) {
    {'Global': {'model_name': String value}} => value.trim(),
    _ => '',
  };
  return (model, name);
}

(int, int) _imageShape(List transforms) {
  const invalid = FormatException('Unsupported PaddleOCR preprocessing');
  (int, int)? shape;
  for (final op in transforms) {
    if (op is! Map || op.length != 1) throw invalid;
    switch (op) {
      case {'DecodeImage': Map image}
          when shape == null &&
              (image['channel_first'] ?? false) == false &&
              const ['BGR', 'RGB'].contains(image['img_mode'] ?? 'RGB'):
      case {'MultiLabelEncode': _} || {'CTCLabelEncode': _} || {'KeepKeys': _}:
        continue;
      case {'RecResizeImg': Map resize}
          when shape == null && (resize['padding'] ?? true) == true:
        shape = switch (resize['image_shape']) {
          [3, int height, int width] => (height, width),
          _ => throw invalid,
        };
      default:
        throw invalid;
    }
  }
  return shape ?? (throw invalid);
}
