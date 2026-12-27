// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchOptions {


/// Create a copy of SearchOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchOptionsCopyWith<SearchOptions> get copyWith => _$SearchOptionsCopyWithImpl<SearchOptions>(this as SearchOptions, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchOptions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchOptions&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.caseSensitive, _this.caseSensitive) || other.caseSensitive == _this.caseSensitive)&&(identical(other.ignoreAccents, _this.ignoreAccents) || other.ignoreAccents == _this.ignoreAccents)&&(identical(other.fuzzy, _this.fuzzy) || other.fuzzy == _this.fuzzy)&&(identical(other.normalize, _this.normalize) || other.normalize == _this.normalize)&&(identical(other.allText, _this.allText) || other.allText == _this.allText)&&(identical(other.tolerancePercent, _this.tolerancePercent) || other.tolerancePercent == _this.tolerancePercent));
}


@override
int get hashCode {
  final _this = this as SearchOptions;
  return Object.hash(runtimeType,_this.mode,_this.caseSensitive,_this.ignoreAccents,_this.fuzzy,_this.normalize,_this.allText,_this.tolerancePercent);
}

@override
String toString() {
  final _this = this as SearchOptions;
  return 'SearchOptions(mode: ${_this.mode}, caseSensitive: ${_this.caseSensitive}, ignoreAccents: ${_this.ignoreAccents}, fuzzy: ${_this.fuzzy}, normalize: ${_this.normalize}, allText: ${_this.allText}, tolerancePercent: ${_this.tolerancePercent})';
}


}

/// @nodoc
abstract mixin class $SearchOptionsCopyWith<$Res>  {
  factory $SearchOptionsCopyWith(SearchOptions value, $Res Function(SearchOptions) _then) = _$SearchOptionsCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: IndexMode.onDemand) IndexMode mode,@JsonKey(readValue: _readFlag) bool caseSensitive,@JsonKey(readValue: _readFlag) bool ignoreAccents,@JsonKey(readValue: _readFlag) bool fuzzy,@JsonKey(readValue: _readFlag) bool normalize,@JsonKey(readValue: _readFlag) bool allText,@JsonKey(fromJson: _readTolerance) int? tolerancePercent
});




}
/// @nodoc
class _$SearchOptionsCopyWithImpl<$Res>
    implements $SearchOptionsCopyWith<$Res> {
  _$SearchOptionsCopyWithImpl(this._self, this._then);

  final SearchOptions _self;
  final $Res Function(SearchOptions) _then;

/// Create a copy of SearchOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? caseSensitive = null,Object? ignoreAccents = null,Object? fuzzy = null,Object? normalize = null,Object? allText = null,Object? tolerancePercent = freezed,}) {
  return _then(SearchOptions(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IndexMode,caseSensitive: null == caseSensitive ? _self.caseSensitive : caseSensitive // ignore: cast_nullable_to_non_nullable
as bool,ignoreAccents: null == ignoreAccents ? _self.ignoreAccents : ignoreAccents // ignore: cast_nullable_to_non_nullable
as bool,fuzzy: null == fuzzy ? _self.fuzzy : fuzzy // ignore: cast_nullable_to_non_nullable
as bool,normalize: null == normalize ? _self.normalize : normalize // ignore: cast_nullable_to_non_nullable
as bool,allText: null == allText ? _self.allText : allText // ignore: cast_nullable_to_non_nullable
as bool,tolerancePercent: freezed == tolerancePercent ? _self.tolerancePercent : tolerancePercent // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



// dart format on
