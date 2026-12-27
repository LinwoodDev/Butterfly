import 'package:freezed_annotation/freezed_annotation.dart';

part 'handwriting_model.freezed.dart';
part 'handwriting_model.g.dart';

/// A single-line recognizer. The image profile uses grayscale pixels,
/// optionally inverted before normalization with (pixel / 255 - mean) / std.
/// The stroke profile samples [pointsPerUnit] points per unit of line height,
/// up to [maxWidth] points per input sequence.
/// The vocabulary lists all CTC output classes, including the blank.
/// Consumers select a compatible runtime using [format] before loading weights.
@freezed
@JsonSerializable()
class const HandwritingModel({
  required final List<String> vocabulary,
  required final int height,
  required final int maxWidth,
  final String task = 'handwriting',
  final String format = 'onnx',
  final String profile = 'ctc-line-v1',
  final int pointsPerUnit = 20,
  final int widthMultiple = 1,
  final int blankIndex = 0,
  final double mean = 0.5,
  final double std = 0.5,
  final bool invert = false,
  final List<String> languages = const [],
  final String license = '',
}) with _$HandwritingModel {
  static HandwritingModel fromJson(Map<String, dynamic> json) {
    if (json['profile'] is! String ||
        json['height'] is! int ||
        json['maxWidth'] is! int ||
        (json['pointsPerUnit'] ?? 20) is! int ||
        (json['widthMultiple'] ?? 1) is! int ||
        (json['blankIndex'] ?? 0) is! int) {
      throw const FormatException('Unsupported handwriting model manifest');
    }
    final model = _$HandwritingModelFromJson(json);
    model.validate();
    return model;
  }

  /// Bound allocations made while rendering a line from an imported file.
  void validate() {
    if (task != 'handwriting' ||
        format.trim().isEmpty ||
        (profile != 'ctc-line-v1' && profile != 'ctc-strokes-v1') ||
        (profile == 'ctc-strokes-v1' && (height != 1 || widthMultiple != 1)) ||
        pointsPerUnit < 1 ||
        pointsPerUnit > 256 ||
        height < 1 ||
        height > 512 ||
        maxWidth < 1 ||
        maxWidth > 8192 ||
        height * maxWidth > 1024 * 1024 ||
        widthMultiple < 1 ||
        maxWidth % widthMultiple != 0 ||
        !mean.isFinite ||
        !std.isFinite ||
        std <= 0 ||
        vocabulary.length < 2 ||
        vocabulary.length > 65536 ||
        // Each token may be emitted repeatedly by the CTC decoder.
        vocabulary.any((token) => token.length > 64) ||
        languages.length > 1024 ||
        languages.any((language) => language.length > 128) ||
        license.length > 512 ||
        blankIndex < 0 ||
        blankIndex >= vocabulary.length) {
      throw const FormatException('Invalid handwriting model parameters');
    }
  }

  Map<String, dynamic> toJson() => _$HandwritingModelToJson(this);
}
