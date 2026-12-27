import 'dart:typed_data';

import 'package:butterfly_api/butterfly_api.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';

// Bound a single score buffer to 32 MiB before it crosses the worker boundary.
const maxScoreCount = 8 * 1024 * 1024;
const _maxElements = 32 * 1024 * 1024;
const _invalid = FormatException('Unsupported ONNX handwriting model');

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
  if (config.maxWidth * config.vocabulary.length > maxScoreCount) {
    throw _invalid;
  }
  final ModelProto model;
  try {
    model = ModelProto.fromBuffer(weights);
  } catch (_) {
    throw _invalid;
  }
  final graph = model.graph;
  if (model.functions.isNotEmpty ||
      model.trainingInfo.isNotEmpty ||
      graph.input.length != 1 ||
      graph.output.length != 1 ||
      graph.node.isEmpty) {
    throw _invalid;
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
    _ => throw _invalid,
  };
  if (dims.length != expected.length) throw _invalid;
  for (var i = 0; i < dims.length; i++) {
    if (!dims[i].hasDimValue()) continue;
    final value = dims[i].dimValue;
    if (expected[i] == null
        ? value <= 0 || value > config.maxWidth
        : value != expected[i]) {
      throw _invalid;
    }
  }
  if (input.elemType != 1 ||
      output.elemType != 1 ||
      (scores.length != 2 && scores.length != 3) ||
      (scores.last.hasDimValue() &&
          scores.last.dimValue != config.vocabulary.length)) {
    throw _invalid;
  }

  for (final dim in scores.take(scores.length - 1)) {
    if (!dim.hasDimValue()) continue;
    if (dim.dimValue <= 0 || dim.dimValue > config.maxWidth) throw _invalid;
  }
  if (scores.length == 3 &&
      scores[0].hasDimValue() &&
      scores[1].hasDimValue() &&
      scores[0].dimValue != 1 &&
      scores[1].dimValue != 1) {
    throw _invalid;
  }

  var constantBytes = 128 * 1024 * 1024;
  void checkTensor(TensorProto tensor) {
    if (tensor.externalData.isNotEmpty ||
        tensor.dataLocation != TensorProto_DataLocation.DEFAULT ||
        tensor.hasSegment() ||
        tensor.dims.length > 8) {
      throw _invalid;
    }
    var elements = 1;
    for (final dim in tensor.dims) {
      if (dim < 0 || dim > _maxElements) throw _invalid;
      // Do not let a zero dimension hide unbounded strides on other axes.
      if (dim > 0) elements *= dim.toInt();
      if (elements > _maxElements) throw _invalid;
    }
    constantBytes -= elements * (tensor.dataType == 1 ? 4 : 8);
    if (constantBytes < 0) throw _invalid;
  }

  var remaining = 4096;
  void checkGraph(GraphProto graph, int depth, Map<String, TensorProto> outer) {
    remaining -= graph.node.length + graph.initializer.length;
    if (depth > 4 || remaining < 0 || graph.sparseInitializer.isNotEmpty) {
      throw _invalid;
    }
    final constants = {...outer};
    for (final tensor in graph.initializer) {
      checkTensor(tensor);
      constants[tensor.name] = tensor;
    }
    for (final node in graph.node) {
      if ((node.domain.isNotEmpty && node.domain != 'ai.onnx') ||
          !_operators.contains(node.opType)) {
        throw _invalid;
      }
      // Only tensor constants have undergone the storage and shape checks.
      if (node.opType == 'Constant' &&
          (node.output.length != 1 ||
              node.attribute.length != 1 ||
              node.attribute.single.name != 'value' ||
              !node.attribute.single.hasT())) {
        throw _invalid;
      }
      if (node.attribute.length > 32 ||
          node.input.length > 256 ||
          node.output.length > 8) {
        throw _invalid;
      }
      for (final attr in node.attribute) {
        if (attr.name == 'hidden_size' &&
            (attr.i <= 0 ||
                attr.i > 2048 ||
                config.maxWidth * attr.i.toInt() * 2 > _maxElements)) {
          throw _invalid;
        }
        if (attr.name == 'pads' ||
            attr.name == 'kernel_shape' ||
            attr.name == 'strides' ||
            attr.name == 'dilations') {
          if (attr.ints.length > 16 ||
              attr.ints.any(
                (v) => v < (attr.name == 'pads' ? 0 : 1) || v > 256,
              )) {
            throw _invalid;
          }
        }
        if (attr.hasSparseTensor() ||
            attr.sparseTensors.isNotEmpty ||
            attr.graphs.isNotEmpty) {
          throw _invalid;
        }
        if (attr.hasT()) {
          checkTensor(attr.t);
          if (node.opType == 'Constant') {
            constants[node.output.single] = attr.t;
          }
        }
        attr.tensors.forEach(checkTensor);
        if (attr.hasG()) {
          if (node.opType != 'If') throw _invalid;
          checkGraph(attr.g, depth + 1, constants);
        }
      }
      _checkAllocation(node, constants);
    }
  }

  checkGraph(graph, 0, const {});
}

// A small INT64 vector can request a large allocation regardless of the
// size of its own tensor. Inspect literal shapes in both protobuf encodings.
// Values computed from intermediate tensors are not statically known.
void _checkAllocation(NodeProto node, Map<String, TensorProto> constants) {
  final index = switch (node.opType) {
    'ConstantOfShape' => 0,
    'Expand' || 'Tile' || 'Pad' => 1,
    _ => null,
  };
  if (index == null) return;
  if (index >= node.input.length) throw _invalid;
  final tensor = constants[node.input[index]];
  if (tensor == null) return;
  final padding = node.opType == 'Pad';
  if (tensor.dataType != 7 ||
      tensor.dims.length != 1 ||
      tensor.dims.first > (padding ? 16 : 8)) {
    throw _invalid;
  }
  final count = tensor.dims.first.toInt();
  final raw = tensor.rawData;
  if (raw.isEmpty
      ? tensor.int64Data.length != count
      : raw.length != count * 8) {
    throw _invalid;
  }
  final bytes = raw.isEmpty
      ? null
      : ByteData.sublistView(Uint8List.fromList(raw));
  var elements = 1;
  for (var i = 0; i < count; i++) {
    // All supported values fit in 32 bits. Avoid getInt64 on dart2js.
    if (bytes != null && bytes.getUint32(i * 8 + 4, Endian.little) != 0) {
      throw _invalid;
    }
    final value =
        bytes?.getUint32(i * 8, Endian.little) ?? tensor.int64Data[i].toInt();
    if (value < 0 || value > (padding ? 256 : _maxElements)) throw _invalid;
    if (!padding && value > 0) elements *= value;
    if (elements > _maxElements || (node.opType == 'Tile' && elements > 256)) {
      throw _invalid;
    }
  }
}
