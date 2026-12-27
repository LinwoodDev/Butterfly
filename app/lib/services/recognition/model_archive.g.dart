// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_archive.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InstalledModel _$InstalledModelFromJson(Map json) => InstalledModel(
  id: json['id'] as String,
  name: json['name'] as String,
  size: (json['size'] as num).toInt(),
  languages: (json['languages'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  license: json['license'] as String? ?? '',
  profile: json['profile'] as String?,
);

Map<String, dynamic> _$InstalledModelToJson(InstalledModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'size': instance.size,
      'languages': instance.languages,
      'license': instance.license,
      'profile': ?instance.profile,
    };
