// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handwriting_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandwritingModel _$HandwritingModelFromJson(Map json) => HandwritingModel(
  vocabulary: (json['vocabulary'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  height: (json['height'] as num).toInt(),
  maxWidth: (json['maxWidth'] as num).toInt(),
  task: json['task'] as String? ?? 'handwriting',
  format: json['format'] as String? ?? 'onnx',
  profile: json['profile'] as String? ?? 'ctc-line-v1',
  pointsPerUnit: (json['pointsPerUnit'] as num?)?.toInt() ?? 20,
  widthMultiple: (json['widthMultiple'] as num?)?.toInt() ?? 1,
  blankIndex: (json['blankIndex'] as num?)?.toInt() ?? 0,
  mean: (json['mean'] as num?)?.toDouble() ?? 0.5,
  std: (json['std'] as num?)?.toDouble() ?? 0.5,
  invert: json['invert'] as bool? ?? false,
  languages:
      (json['languages'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  license: json['license'] as String? ?? '',
);

Map<String, dynamic> _$HandwritingModelToJson(HandwritingModel instance) =>
    <String, dynamic>{
      'vocabulary': instance.vocabulary,
      'height': instance.height,
      'maxWidth': instance.maxWidth,
      'task': instance.task,
      'format': instance.format,
      'profile': instance.profile,
      'pointsPerUnit': instance.pointsPerUnit,
      'widthMultiple': instance.widthMultiple,
      'blankIndex': instance.blankIndex,
      'mean': instance.mean,
      'std': instance.std,
      'invert': instance.invert,
      'languages': instance.languages,
      'license': instance.license,
    };
