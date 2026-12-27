// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchOptions _$SearchOptionsFromJson(Map json) => SearchOptions(
  mode:
      $enumDecodeNullable(
        _$IndexModeEnumMap,
        json['mode'],
        unknownValue: IndexMode.onDemand,
      ) ??
      IndexMode.onDemand,
  caseSensitive: _readFlag(json, 'caseSensitive') as bool? ?? false,
  ignoreAccents: _readFlag(json, 'ignoreAccents') as bool? ?? false,
  fuzzy: _readFlag(json, 'fuzzy') as bool? ?? true,
  normalize: _readFlag(json, 'normalize') as bool? ?? true,
  allText: _readFlag(json, 'allText') as bool? ?? false,
  tolerancePercent: _readTolerance(json['tolerancePercent']),
);

Map<String, dynamic> _$SearchOptionsToJson(SearchOptions instance) =>
    <String, dynamic>{
      'mode': _$IndexModeEnumMap[instance.mode]!,
      'caseSensitive': instance.caseSensitive,
      'ignoreAccents': instance.ignoreAccents,
      'fuzzy': instance.fuzzy,
      'normalize': instance.normalize,
      'allText': instance.allText,
      'tolerancePercent': instance.tolerancePercent,
    };

const _$IndexModeEnumMap = {
  IndexMode.disabled: 'disabled',
  IndexMode.onDemand: 'onDemand',
  IndexMode.automatic: 'automatic',
};
