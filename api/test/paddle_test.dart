import 'dart:convert';

import 'package:test/test.dart';

import '../tool/paddle.dart';

void main() {
  const config = '''
Global: {model_name: My handwriting}
PreProcess:
  transform_ops:
    - DecodeImage: {img_mode: BGR, channel_first: false}
    - RecResizeImg: {image_shape: [3, 32, 256]}
PostProcess:
  name: CTCLabelDecode
  character_dict: [ä, 𐐀, ä]
''';

  test('reads a custom PaddleOCR export and preserves class positions', () {
    final (model, name) = packPaddle(utf8.encode(config));
    expect(name, 'My handwriting');
    expect((model.channels, model.height, model.minWidth), (3, 32, 256));
    expect(model.vocabulary, ['', 'ä', '𐐀', 'ä', ' ']);
    final noSpace = packPaddle(utf8.encode('$config  use_space_char: false'));
    expect(noSpace.$1.vocabulary, ['', 'ä', '𐐀', 'ä']);
  });

  test('rejects incompatible preprocessing and decoding', () {
    for (final invalid in [
      config.replaceFirst('RecResizeImg', 'NormalizeImage'),
      config.replaceFirst('CTCLabelDecode', 'AttentionLabelDecode'),
    ]) {
      expect(() => packPaddle(utf8.encode(invalid)), throwsFormatException);
    }
  });
}
