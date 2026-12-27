// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'model_archive.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InstalledModel {


/// Create a copy of InstalledModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstalledModelCopyWith<InstalledModel> get copyWith => _$InstalledModelCopyWithImpl<InstalledModel>(this as InstalledModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InstalledModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InstalledModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.size, _this.size) || other.size == _this.size)&&const DeepCollectionEquality().equals(other.languages, _this.languages)&&(identical(other.license, _this.license) || other.license == _this.license)&&(identical(other.profile, _this.profile) || other.profile == _this.profile));
}


@override
int get hashCode {
  final _this = this as InstalledModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.size,const DeepCollectionEquality().hash(_this.languages),_this.license,_this.profile);
}

@override
String toString() {
  final _this = this as InstalledModel;
  return 'InstalledModel(id: ${_this.id}, name: ${_this.name}, size: ${_this.size}, languages: ${_this.languages}, license: ${_this.license}, profile: ${_this.profile})';
}


}

/// @nodoc
abstract mixin class $InstalledModelCopyWith<$Res>  {
  factory $InstalledModelCopyWith(InstalledModel value, $Res Function(InstalledModel) _then) = _$InstalledModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, int size, List<String> languages, String license, String? profile
});




}
/// @nodoc
class _$InstalledModelCopyWithImpl<$Res>
    implements $InstalledModelCopyWith<$Res> {
  _$InstalledModelCopyWithImpl(this._self, this._then);

  final InstalledModel _self;
  final $Res Function(InstalledModel) _then;

/// Create a copy of InstalledModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? size = null,Object? languages = null,Object? license = null,Object? profile = freezed,}) {
  return _then(InstalledModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,languages: null == languages ? _self.languages : languages // ignore: cast_nullable_to_non_nullable
as List<String>,license: null == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as String,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



// dart format on
