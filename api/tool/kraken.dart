import 'dart:convert';
import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:fixnum/fixnum.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';

/// Adapt a Kraken RGB line export with [batch, classes, steps] CTC scores.
(HandwritingModel, Uint8List) convertKraken(
  Uint8List config,
  Uint8List weights,
) {
  final codec = jsonDecode(utf8.decode(config)) as Map<String, dynamic>;
  final classes = codec['classes'];
  final blank = codec['brancoIndice'];
  final characters = codec['caracteres'];
  const invalidCodec = FormatException('Invalid Kraken character mapping');
  if (classes is! int ||
      classes < 2 ||
      classes > 65536 ||
      blank is! int ||
      blank < 0 ||
      blank >= classes ||
      characters is! Map<String, dynamic> ||
      characters.length != classes - 1) {
    throw invalidCodec;
  }
  final vocabulary = List.filled(classes, '');
  characters.forEach((char, index) {
    if (char.isEmpty ||
        index is! int ||
        index < 0 ||
        index >= classes ||
        index == blank ||
        vocabulary[index].isNotEmpty) {
      throw invalidCodec;
    }
    vocabulary[index] = char;
  });

  final model = ModelProto.fromBuffer(weights);
  final graph = model.graph;
  const invalidGraph = FormatException(
    'Expected a matching Kraken RGB line graph',
  );
  // Pad takes its margins as a tensor starting with ONNX opset 11.
  if (graph.input.length != 1 ||
      graph.output.length != 1 ||
      !model.opsetImport.any((op) => op.domain.isEmpty && op.version >= 11)) {
    throw invalidGraph;
  }
  final image = graph.input.single;
  final scores = graph.output.single;
  final input = image.type.tensorType.shape.dim;
  final output = scores.type.tensorType.shape.dim;
  if (image.name.isEmpty ||
      scores.name.isEmpty ||
      image.name == scores.name ||
      image.type.tensorType.elemType != TensorProto_DataType.FLOAT.value ||
      scores.type.tensorType.elemType != TensorProto_DataType.FLOAT.value ||
      input.length != 4 ||
      (input[0].hasDimValue() && input[0].dimValue != 1) ||
      input[1].dimValue != 3 ||
      input[2].dimValue < 1 ||
      input[3].hasDimValue() ||
      output.length != 3 ||
      (output[0].hasDimValue() && output[0].dimValue != 1) ||
      output[1].dimValue != classes) {
    throw invalidGraph;
  }
  final profile = HandwritingModel(
    vocabulary: vocabulary,
    height: input[2].dimValue.toInt(),
    maxWidth: 2048,
    widthMultiple: 8,
    blankIndex: blank,
    outputOrder: HandwritingOutputOrder.visual,
    invert: true,
    mean: 0,
    std: 1,
  );
  profile.validate();

  final used = {
    image.name,
    scores.name,
    for (final tensor in graph.initializer) tensor.name,
    for (final node in graph.node) ...node.output,
  };
  String fresh(String name) {
    for (var i = 0; ; i++) {
      final candidate = '${name}_$i';
      if (used.add(candidate)) return candidate;
    }
  }

  // Supply inverted RGB with 16 white pixels on either side.
  final margins = fresh('margins');
  final padded = fresh('padded');
  final original = image.name;
  image.name = fresh('gray');
  input[1].dimValue = Int64.ONE;
  graph.initializer.add(
    TensorProto(
      name: margins,
      dataType: TensorProto_DataType.INT64.value,
      dims: [Int64(8)],
      int64Data: [0, 0, 0, 16, 0, 0, 0, 16].map(Int64.new),
    ),
  );
  graph.node.insertAll(0, [
    NodeProto(opType: 'Pad', input: [image.name, margins], output: [padded]),
    NodeProto(
      opType: 'Concat',
      input: List.filled(3, padded),
      output: [original],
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
  final transposed = fresh('ctc');
  graph.node.add(
    NodeProto(
      opType: 'Transpose',
      input: [scores.name],
      output: [transposed],
      attribute: [
        AttributeProto(
          name: 'perm',
          type: AttributeProto_AttributeType.INTS,
          ints: [Int64.ZERO, Int64(2), Int64.ONE],
        ),
      ],
    ),
  );
  scores.name = transposed;
  output.add(output.removeAt(1));
  return (profile, model.writeToBuffer());
}
