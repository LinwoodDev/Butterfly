import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';

// Only standard inference operators needed for supported line recognizers.
// In particular, never accept custom domains, training graphs or loops.
const _operators = {
  'Add',
  'AveragePool',
  'BatchNormalization',
  'Cast',
  'Concat',
  'Constant',
  'ConstantOfShape',
  'Conv',
  'Div',
  'Equal',
  'Erf',
  'Expand',
  'Flatten',
  'Gather',
  'Gemm',
  'HardSigmoid',
  'Identity',
  'If',
  'LSTM',
  'LayerNormalization',
  'LogSoftmax',
  'MatMul',
  'MaxPool',
  'Mul',
  'Neg',
  'Pad',
  'ReduceMean',
  'Relu',
  'Reshape',
  'Shape',
  'Sigmoid',
  'Slice',
  'Softmax',
  'Squeeze',
  'Sub',
  'Tanh',
  'Tile',
  'Transpose',
  'Unsqueeze',
};

/// Reject unsupported archives before installing them. This is a compatibility
/// check, not a sandbox: intermediate tensors may depend on the input data.
void validateOnnx(HandwritingModel config, Uint8List weights) {
  const invalid = FormatException('Unsupported ONNX handwriting model');
  final ModelProto model;
  try {
    model = ModelProto.fromBuffer(weights);
  } catch (_) {
    throw invalid;
  }
  final graph = model.graph;
  if (model.functions.isNotEmpty ||
      model.trainingInfo.isNotEmpty ||
      graph.input.length != 1 ||
      graph.output.length != 1 ||
      graph.node.isEmpty) {
    throw invalid;
  }
  final input = graph.input.single.type.tensorType;
  final output = graph.output.single.type.tensorType;
  final dims = input.shape.dim;
  final scores = output.shape.dim;
  // The dynamic dimension is the sequence length for pen strokes and the
  // image width for raster input. A fixed dimension must match the profile.
  final expected = switch (config.profile) {
    'ctc-strokes-v1' => [null, 1, 3],
    'ctc-line-v1' => [1, 1, config.height, null],
    _ => throw invalid,
  };
  if (dims.length != expected.length) throw invalid;
  for (var i = 0; i < dims.length; i++) {
    if (expected[i] != null &&
        dims[i].hasDimValue() &&
        dims[i].dimValue != expected[i]) {
      throw invalid;
    }
  }
  if (input.elemType != 1 ||
      output.elemType != 1 ||
      (scores.length != 2 && scores.length != 3) ||
      (scores.last.hasDimValue() &&
          scores.last.dimValue != config.vocabulary.length)) {
    throw invalid;
  }

  void checkTensor(TensorProto tensor) {
    if (tensor.externalData.isNotEmpty ||
        tensor.dataLocation != TensorProto_DataLocation.DEFAULT ||
        tensor.dims.length > 8) {
      throw invalid;
    }
    var elements = 1;
    for (final dim in tensor.dims) {
      if (dim < 0 || dim > 33554432) throw invalid;
      elements *= dim.toInt();
      if (elements > 33554432) throw invalid;
    }
  }

  var remaining = 4096;
  void checkGraph(GraphProto graph, int depth) {
    remaining -= graph.node.length + graph.initializer.length;
    if (depth > 4 || remaining < 0 || graph.sparseInitializer.isNotEmpty) {
      throw invalid;
    }
    graph.initializer.forEach(checkTensor);
    for (final node in graph.node) {
      if ((node.domain.isNotEmpty && node.domain != 'ai.onnx') ||
          !_operators.contains(node.opType)) {
        throw invalid;
      }
      for (final attr in node.attribute) {
        if (attr.hasSparseTensor() ||
            attr.sparseTensors.isNotEmpty ||
            attr.graphs.isNotEmpty) {
          throw invalid;
        }
        if (attr.hasT()) checkTensor(attr.t);
        attr.tensors.forEach(checkTensor);
        if (attr.hasG()) {
          if (node.opType != 'If') throw invalid;
          checkGraph(attr.g, depth + 1);
        }
      }
    }
  }

  checkGraph(graph, 0);
}
