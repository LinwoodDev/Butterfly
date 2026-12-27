// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'handwriting_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HandwritingModel {


/// Create a copy of HandwritingModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HandwritingModelCopyWith<HandwritingModel> get copyWith => _$HandwritingModelCopyWithImpl<HandwritingModel>(this as HandwritingModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HandwritingModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HandwritingModel&&const DeepCollectionEquality().equals(other.vocabulary, _this.vocabulary)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.maxWidth, _this.maxWidth) || other.maxWidth == _this.maxWidth)&&(identical(other.task, _this.task) || other.task == _this.task)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.pointsPerUnit, _this.pointsPerUnit) || other.pointsPerUnit == _this.pointsPerUnit)&&(identical(other.widthMultiple, _this.widthMultiple) || other.widthMultiple == _this.widthMultiple)&&(identical(other.blankIndex, _this.blankIndex) || other.blankIndex == _this.blankIndex)&&(identical(other.mean, _this.mean) || other.mean == _this.mean)&&(identical(other.std, _this.std) || other.std == _this.std)&&(identical(other.invert, _this.invert) || other.invert == _this.invert)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&(identical(other.license, _this.license) || other.license == _this.license));
}


@override
int get hashCode {
  final _this = this as HandwritingModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.vocabulary),_this.height,_this.maxWidth,_this.task,_this.format,_this.profile,_this.pointsPerUnit,_this.widthMultiple,_this.blankIndex,_this.mean,_this.std,_this.invert,const DeepCollectionEquality().hash(_this.languages),_this.license);
}

@override
String toString() {
  final _this = this as HandwritingModel;
  return 'HandwritingModel(vocabulary: ${_this.vocabulary}, height: ${_this.height}, maxWidth: ${_this.maxWidth}, task: ${_this.task}, format: ${_this.format}, profile: ${_this.profile}, pointsPerUnit: ${_this.pointsPerUnit}, widthMultiple: ${_this.widthMultiple}, blankIndex: ${_this.blankIndex}, mean: ${_this.mean}, std: ${_this.std}, invert: ${_this.invert}, languages: ${_this.languages}, license: ${_this.license})';
}


}

/// @nodoc
abstract mixin class $HandwritingModelCopyWith<$Res>  {
  factory $HandwritingModelCopyWith(HandwritingModel value, $Res Function(HandwritingModel) _then) = _$HandwritingModelCopyWithImpl;
@useResult
$Res call({
 List<String> vocabulary, int height, int maxWidth, String task, String format, String profile, int pointsPerUnit, int widthMultiple, int blankIndex, double mean, double std, bool invert, List<String> languages, String license
});




}
/// @nodoc
class _$HandwritingModelCopyWithImpl<$Res>
    implements $HandwritingModelCopyWith<$Res> {
  _$HandwritingModelCopyWithImpl(this._self, this._then);

  final HandwritingModel _self;
  final $Res Function(HandwritingModel) _then;

/// Create a copy of HandwritingModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vocabulary = null,Object? height = null,Object? maxWidth = null,Object? task = null,Object? format = null,Object? profile = null,Object? pointsPerUnit = null,Object? widthMultiple = null,Object? blankIndex = null,Object? mean = null,Object? std = null,Object? invert = null,Object? languages = null,Object? license = null,}) {
  return _then(HandwritingModel(
vocabulary: null == vocabulary ? _self.vocabulary : vocabulary // ignore: cast_nullable_to_non_nullable
as List<String>,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,maxWidth: null == maxWidth ? _self.maxWidth : maxWidth // ignore: cast_nullable_to_non_nullable
as int,task: null == task ? _self.task : task // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as String,pointsPerUnit: null == pointsPerUnit ? _self.pointsPerUnit : pointsPerUnit // ignore: cast_nullable_to_non_nullable
as int,widthMultiple: null == widthMultiple ? _self.widthMultiple : widthMultiple // ignore: cast_nullable_to_non_nullable
as int,blankIndex: null == blankIndex ? _self.blankIndex : blankIndex // ignore: cast_nullable_to_non_nullable
as int,mean: null == mean ? _self.mean : mean // ignore: cast_nullable_to_non_nullable
as double,std: null == std ? _self.std : std // ignore: cast_nullable_to_non_nullable
as double,invert: null == invert ? _self.invert : invert // ignore: cast_nullable_to_non_nullable
as bool,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,license: null == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



// dart format on
