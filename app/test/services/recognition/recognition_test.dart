import 'dart:typed_data';

import 'package:butterfly/services/recognition/recognition.dart';
import 'package:butterfly/services/recognition/runtime.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onnx_runtime_dart/onnx_proto.dart';

import 'onnx_fixture.dart';

void main() {
  const config = HandwritingModel(
    height: 2,
    maxWidth: 12,
    blankIndex: 1,
    vocabulary: ['ä', '', '漢'],
  );

  test('normalizes and optionally inverts grayscale pixels', () {
    final pixels = Uint8List.fromList([0, 255]);
    expect(normalizeInk(pixels, config), [-1, 1]);
    expect(
      normalizeInk(pixels, config.copyWith(invert: true, mean: 0, std: 1)),
      [1, 0],
    );
  });

  test('CTC decodes Unicode repeats separated by blanks', () {
    final data = Float32List.fromList([
      1,
      0,
      0,
      1,
      0,
      0,
      0,
      1,
      0,
      1,
      0,
      0,
      0,
      0,
      1,
    ]);
    for (final shape in [
      [1, 5, 3],
      [5, 1, 3],
      [5, 3],
    ]) {
      expect(decodeHandwritingLine((data: data, shape: shape), config), 'ää漢');
    }
    for (final shape in [
      [1, 3, 5],
      [2, 5, 3],
      [4, 3],
      <int>[],
    ]) {
      expect(
        () => decodeHandwritingLine((data: data, shape: shape), config),
        throwsFormatException,
      );
    }
    data[2] = double.nan;
    expect(
      () => decodeHandwritingLine((data: data, shape: [5, 3]), config),
      throwsFormatException,
    );
  });

  test('fixed input width requires matching fixed raster preprocessing', () {
    final model = ModelProto.fromBuffer(flattenModel());
    final dims = model.graph.input.single.type.tensorType.shape.dim;
    dims.last.dimValue = dims[2].dimValue;
    final weights = model.writeToBuffer();
    final fixed = config.copyWith(maxWidth: 2, widthMultiple: 2);
    validateModelPayload(fixed, weights);
    expect(
      () => validateModelPayload(fixed.copyWith(widthMultiple: 1), weights),
      throwsFormatException,
    );
    expect(
      () => validateModelPayload(config.copyWith(widthMultiple: 12), weights),
      throwsFormatException,
    );
  });

  test('bounds allocation shapes in raw and inline ONNX constants', () {
    final model = ModelProto.fromBuffer(flattenModel());
    final graph = model.graph;
    final two = graph.input.single.type.tensorType.shape.dim[2].dimValue;
    final shape = TensorProto(name: 'shape', dims: [two], dataType: 7);
    graph.initializer.add(shape);
    graph.node.single
      ..opType = 'ConstantOfShape'
      ..input[0] = 'shape'
      ..attribute.clear();
    void validate() => validateModelPayload(config, model.writeToBuffer());
    shape.int64Data.addAll([two, two]);
    validate();
    shape.int64Data[0] = two * 20000000;
    expect(validate, throwsFormatException);
    shape.int64Data.clear();
    final bytes = ByteData(16)
      ..setUint32(0, 8192, Endian.little)
      ..setUint32(8, 8192, Endian.little);
    shape.rawData = bytes.buffer.asUint8List();
    expect(validate, throwsFormatException);
  });

  test('rejects custom operations, control loops and external data', () {
    for (final change in <void Function(GraphProto)>[
      (graph) => graph.node.single.domain = 'custom',
      (graph) => graph.node.single.opType = 'Loop',
      (graph) => graph.initializer.add(
        TensorProto(dataLocation: TensorProto_DataLocation.EXTERNAL),
      ),
      (graph) => graph.node.single.attribute.add(
        AttributeProto(
          t: TensorProto(dataLocation: TensorProto_DataLocation.EXTERNAL),
        ),
      ),
    ]) {
      final model = ModelProto.fromBuffer(flattenModel());
      change(model.graph);
      expect(
        () => validateModelPayload(config, model.writeToBuffer()),
        throwsFormatException,
      );
    }
  });
}
