import 'dart:convert';
import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:crypto/crypto.dart';
import 'package:fixnum/fixnum.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';

(HandwritingModel, Uint8List) convertKraken(
  Uint8List config,
  Uint8List weights,
) {
  if (sha256.convert(config).toString() !=
          '2e4a7f570276883c105eb9b12658e4ecf5fb094376d68080f56ee1e3684db39c' ||
      sha256.convert(weights).toString() !=
          '8a9442932438bd8b41506f863fd59e3d9708463472e403f8e1deef78e2b5c3a4') {
    throw const FormatException(
      'Expected Kraken codec.json and htr-small-fp32.onnx',
    );
  }
  final model = ModelProto.fromBuffer(weights);
  final codec = jsonDecode(utf8.decode(config)) as Map<String, dynamic>;
  final vocabulary = List.filled(codec['classes'] as int, '');
  (codec['caracteres'] as Map<String, dynamic>).forEach((char, index) {
    vocabulary[index as int] = char;
  });
  final profile = HandwritingModel(
    vocabulary: vocabulary,
    height: 96,
    maxWidth: 2048,
    widthMultiple: 8,
    blankIndex: codec['brancoIndice'] as int,
    invert: true,
    mean: 0,
    std: 1,
    license: 'Apache-2.0',
  );

  // PP-OCRv6 expects inverted RGB with 16 white pixels on either side.
  final graph = model.graph;
  graph.input.single.name = 'gray';
  final input = graph.input.single.type.tensorType.shape.dim;
  input[1].dimValue = Int64.ONE;
  input[3].dimParam = 'width';
  graph.initializer.add(
    TensorProto(
      name: 'margins',
      dataType: TensorProto_DataType.INT64.value,
      dims: [Int64(8)],
      int64Data: [0, 0, 0, 16, 0, 0, 0, 16].map(Int64.new),
    ),
  );
  graph.node.insertAll(0, [
    NodeProto(opType: 'Pad', input: ['gray', 'margins'], output: ['padded']),
    NodeProto(
      opType: 'Concat',
      input: List.filled(3, 'padded'),
      output: ['imagem'],
      attribute: [
        AttributeProto(
          name: 'axis',
          type: AttributeProto_AttributeType.INT,
          i: Int64.ONE,
        ),
      ],
    ),
  ]);
  // Butterfly decodes classes on the last axis.
  graph.node.add(
    NodeProto(
      opType: 'Transpose',
      input: ['probs'],
      output: ['ctc'],
      attribute: [
        AttributeProto(
          name: 'perm',
          type: AttributeProto_AttributeType.INTS,
          ints: [Int64.ZERO, Int64(2), Int64.ONE],
        ),
      ],
    ),
  );
  graph.output.single.name = 'ctc';
  final shape = graph.output.single.type.tensorType.shape.dim;
  shape[1].dimParam = 'steps';
  shape[2].dimValue = Int64(vocabulary.length);
  return (profile, model.writeToBuffer());
}

const krakenNotice = '''
Benjamin Kiessling, ALMAnaCH / Inria Paris, PP-OCRv6 (small) multilingual
handwritten and printed text recognition model (2026).
https://zenodo.org/records/21788405
Architecture: PaddleOCR PP-OCRv6 (Apache-2.0).
ONNX conversion by Epryx, 2026, https://huggingface.co/Magn1mf/pp-ocrv6-small-htr-onnx
Modified for Butterfly by adding grayscale to RGB conversion, padding
and output transposition to the ONNX graph. Training weights unchanged.
''';
