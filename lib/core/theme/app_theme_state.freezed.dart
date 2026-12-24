// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_theme_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ThemeCustomization {

 int? get primaryHex; int? get accentHex; int? get surfaceBgHex;
/// Create a copy of ThemeCustomization
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ThemeCustomizationCopyWith<ThemeCustomization> get copyWith => _$ThemeCustomizationCopyWithImpl<ThemeCustomization>(this as ThemeCustomization, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ThemeCustomization;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ThemeCustomization&&(identical(other.primaryHex, _this.primaryHex) || other.primaryHex == _this.primaryHex)&&(identical(other.accentHex, _this.accentHex) || other.accentHex == _this.accentHex)&&(identical(other.surfaceBgHex, _this.surfaceBgHex) || other.surfaceBgHex == _this.surfaceBgHex));
}


@override
int get hashCode {
  final _this = this as ThemeCustomization;
  return Object.hash(runtimeType,_this.primaryHex,_this.accentHex,_this.surfaceBgHex);
}

@override
String toString() {
  final _this = this as ThemeCustomization;
  return 'ThemeCustomization(primaryHex: ${_this.primaryHex}, accentHex: ${_this.accentHex}, surfaceBgHex: ${_this.surfaceBgHex})';
}


}

/// @nodoc
abstract mixin class $ThemeCustomizationCopyWith<$Res>  {
  factory $ThemeCustomizationCopyWith(ThemeCustomization value, $Res Function(ThemeCustomization) _then) = _$ThemeCustomizationCopyWithImpl;
@useResult
$Res call({
 int? primaryHex, int? accentHex, int? surfaceBgHex
});




}
/// @nodoc
class _$ThemeCustomizationCopyWithImpl<$Res>
    implements $ThemeCustomizationCopyWith<$Res> {
  _$ThemeCustomizationCopyWithImpl(this._self, this._then);

  final ThemeCustomization _self;
  final $Res Function(ThemeCustomization) _then;

/// Create a copy of ThemeCustomization
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? primaryHex = freezed,Object? accentHex = freezed,Object? surfaceBgHex = freezed,}) {
  return _then(ThemeCustomization(
primaryHex: freezed == primaryHex ? _self.primaryHex : primaryHex // ignore: cast_nullable_to_non_nullable
as int?,accentHex: freezed == accentHex ? _self.accentHex : accentHex // ignore: cast_nullable_to_non_nullable
as int?,surfaceBgHex: freezed == surfaceBgHex ? _self.surfaceBgHex : surfaceBgHex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ThemeCustomization].
extension ThemeCustomizationPatterns on ThemeCustomization {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ThemeCustomization value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ThemeCustomization() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ThemeCustomization value)  $default,){
final _that = this;
switch (_that) {
case _ThemeCustomization():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ThemeCustomization value)?  $default,){
final _that = this;
switch (_that) {
case _ThemeCustomization() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? primaryHex,  int? accentHex,  int? surfaceBgHex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ThemeCustomization() when $default != null:
return $default(_that.primaryHex,_that.accentHex,_that.surfaceBgHex);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? primaryHex,  int? accentHex,  int? surfaceBgHex)  $default,) {final _that = this;
switch (_that) {
case _ThemeCustomization():
return $default(_that.primaryHex,_that.accentHex,_that.surfaceBgHex);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? primaryHex,  int? accentHex,  int? surfaceBgHex)?  $default,) {final _that = this;
switch (_that) {
case _ThemeCustomization() when $default != null:
return $default(_that.primaryHex,_that.accentHex,_that.surfaceBgHex);case _:
  return null;

}
}

}

/// @nodoc


class _ThemeCustomization extends ThemeCustomization {
  const _ThemeCustomization({this.primaryHex, this.accentHex, this.surfaceBgHex}): super._();
  

@override final  int? primaryHex;
@override final  int? accentHex;
@override final  int? surfaceBgHex;

/// Create a copy of ThemeCustomization
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ThemeCustomizationCopyWith<_ThemeCustomization> get copyWith => __$ThemeCustomizationCopyWithImpl<_ThemeCustomization>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ThemeCustomization&&(identical(other.primaryHex, primaryHex) || other.primaryHex == primaryHex)&&(identical(other.accentHex, accentHex) || other.accentHex == accentHex)&&(identical(other.surfaceBgHex, surfaceBgHex) || other.surfaceBgHex == surfaceBgHex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,primaryHex,accentHex,surfaceBgHex);
}

@override
String toString() {
    return 'ThemeCustomization(primaryHex: $primaryHex, accentHex: $accentHex, surfaceBgHex: $surfaceBgHex)';
}


}

/// @nodoc
abstract mixin class _$ThemeCustomizationCopyWith<$Res> implements $ThemeCustomizationCopyWith<$Res> {
  factory _$ThemeCustomizationCopyWith(_ThemeCustomization value, $Res Function(_ThemeCustomization) _then) = __$ThemeCustomizationCopyWithImpl;
@override @useResult
$Res call({
 int? primaryHex, int? accentHex, int? surfaceBgHex
});




}
/// @nodoc
class __$ThemeCustomizationCopyWithImpl<$Res>
    implements _$ThemeCustomizationCopyWith<$Res> {
  __$ThemeCustomizationCopyWithImpl(this._self, this._then);

  final _ThemeCustomization _self;
  final $Res Function(_ThemeCustomization) _then;

/// Create a copy of ThemeCustomization
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? primaryHex = freezed,Object? accentHex = freezed,Object? surfaceBgHex = freezed,}) {
  return _then(_ThemeCustomization(
primaryHex: freezed == primaryHex ? _self.primaryHex : primaryHex // ignore: cast_nullable_to_non_nullable
as int?,accentHex: freezed == accentHex ? _self.accentHex : accentHex // ignore: cast_nullable_to_non_nullable
as int?,surfaceBgHex: freezed == surfaceBgHex ? _self.surfaceBgHex : surfaceBgHex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$AppThemeState {

 MihuuThemePreset get activePreset; MihuuAppearanceMode get appearanceMode; MihuuFontFamily get fontFamily; bool get showNavLabels; Map<MihuuThemePreset, ThemeCustomization> get overrides;
/// Create a copy of AppThemeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppThemeStateCopyWith<AppThemeState> get copyWith => _$AppThemeStateCopyWithImpl<AppThemeState>(this as AppThemeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppThemeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppThemeState&&(identical(other.activePreset, _this.activePreset) || other.activePreset == _this.activePreset)&&(identical(other.appearanceMode, _this.appearanceMode) || other.appearanceMode == _this.appearanceMode)&&(identical(other.fontFamily, _this.fontFamily) || other.fontFamily == _this.fontFamily)&&(identical(other.showNavLabels, _this.showNavLabels) || other.showNavLabels == _this.showNavLabels)&&const DeepCollectionEquality().equals(other.overrides, _this.overrides));
}


@override
int get hashCode {
  final _this = this as AppThemeState;
  return Object.hash(runtimeType,_this.activePreset,_this.appearanceMode,_this.fontFamily,_this.showNavLabels,const DeepCollectionEquality().hash(_this.overrides));
}

@override
String toString() {
  final _this = this as AppThemeState;
  return 'AppThemeState(activePreset: ${_this.activePreset}, appearanceMode: ${_this.appearanceMode}, fontFamily: ${_this.fontFamily}, showNavLabels: ${_this.showNavLabels}, overrides: ${_this.overrides})';
}


}

/// @nodoc
abstract mixin class $AppThemeStateCopyWith<$Res>  {
  factory $AppThemeStateCopyWith(AppThemeState value, $Res Function(AppThemeState) _then) = _$AppThemeStateCopyWithImpl;
@useResult
$Res call({
 MihuuThemePreset activePreset, MihuuAppearanceMode appearanceMode, MihuuFontFamily fontFamily, bool showNavLabels, Map<MihuuThemePreset, ThemeCustomization> overrides
});




}
/// @nodoc
class _$AppThemeStateCopyWithImpl<$Res>
    implements $AppThemeStateCopyWith<$Res> {
  _$AppThemeStateCopyWithImpl(this._self, this._then);

  final AppThemeState _self;
  final $Res Function(AppThemeState) _then;

/// Create a copy of AppThemeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? activePreset = null,Object? appearanceMode = null,Object? fontFamily = null,Object? showNavLabels = null,Object? overrides = null,}) {
  return _then(AppThemeState(
activePreset: null == activePreset ? _self.activePreset : activePreset // ignore: cast_nullable_to_non_nullable
as MihuuThemePreset,appearanceMode: null == appearanceMode ? _self.appearanceMode : appearanceMode // ignore: cast_nullable_to_non_nullable
as MihuuAppearanceMode,fontFamily: null == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as MihuuFontFamily,showNavLabels: null == showNavLabels ? _self.showNavLabels : showNavLabels // ignore: cast_nullable_to_non_nullable
as bool,overrides: null == overrides ? _self.overrides : overrides // ignore: cast_nullable_to_non_nullable
as Map<MihuuThemePreset, ThemeCustomization>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppThemeState].
extension AppThemeStatePatterns on AppThemeState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppThemeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppThemeState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppThemeState value)  $default,){
final _that = this;
switch (_that) {
case _AppThemeState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppThemeState value)?  $default,){
final _that = this;
switch (_that) {
case _AppThemeState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MihuuThemePreset activePreset,  MihuuAppearanceMode appearanceMode,  MihuuFontFamily fontFamily,  bool showNavLabels,  Map<MihuuThemePreset, ThemeCustomization> overrides)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppThemeState() when $default != null:
return $default(_that.activePreset,_that.appearanceMode,_that.fontFamily,_that.showNavLabels,_that.overrides);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MihuuThemePreset activePreset,  MihuuAppearanceMode appearanceMode,  MihuuFontFamily fontFamily,  bool showNavLabels,  Map<MihuuThemePreset, ThemeCustomization> overrides)  $default,) {final _that = this;
switch (_that) {
case _AppThemeState():
return $default(_that.activePreset,_that.appearanceMode,_that.fontFamily,_that.showNavLabels,_that.overrides);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MihuuThemePreset activePreset,  MihuuAppearanceMode appearanceMode,  MihuuFontFamily fontFamily,  bool showNavLabels,  Map<MihuuThemePreset, ThemeCustomization> overrides)?  $default,) {final _that = this;
switch (_that) {
case _AppThemeState() when $default != null:
return $default(_that.activePreset,_that.appearanceMode,_that.fontFamily,_that.showNavLabels,_that.overrides);case _:
  return null;

}
}

}

/// @nodoc


class _AppThemeState extends AppThemeState {
  const _AppThemeState({this.activePreset = MihuuThemePreset.minimal, this.appearanceMode = MihuuAppearanceMode.system, this.fontFamily = MihuuFontFamily.plusJakartaSans, this.showNavLabels = false,  Map<MihuuThemePreset, ThemeCustomization> overrides = const <MihuuThemePreset, ThemeCustomization>{}}): _overrides = overrides,super._();
  

@override@JsonKey() final  MihuuThemePreset activePreset;
@override@JsonKey() final  MihuuAppearanceMode appearanceMode;
@override@JsonKey() final  MihuuFontFamily fontFamily;
@override@JsonKey() final  bool showNavLabels;
 final  Map<MihuuThemePreset, ThemeCustomization> _overrides;
@override@JsonKey() Map<MihuuThemePreset, ThemeCustomization> get overrides {
  if (_overrides is EqualUnmodifiableMapView) return _overrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_overrides);
}


/// Create a copy of AppThemeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppThemeStateCopyWith<_AppThemeState> get copyWith => __$AppThemeStateCopyWithImpl<_AppThemeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppThemeState&&(identical(other.activePreset, activePreset) || other.activePreset == activePreset)&&(identical(other.appearanceMode, appearanceMode) || other.appearanceMode == appearanceMode)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.showNavLabels, showNavLabels) || other.showNavLabels == showNavLabels)&&const DeepCollectionEquality().equals(other.overrides, _overrides));
}


@override
int get hashCode {
    return Object.hash(runtimeType,activePreset,appearanceMode,fontFamily,showNavLabels,const DeepCollectionEquality().hash(_overrides));
}

@override
String toString() {
    return 'AppThemeState(activePreset: $activePreset, appearanceMode: $appearanceMode, fontFamily: $fontFamily, showNavLabels: $showNavLabels, overrides: $overrides)';
}


}

/// @nodoc
abstract mixin class _$AppThemeStateCopyWith<$Res> implements $AppThemeStateCopyWith<$Res> {
  factory _$AppThemeStateCopyWith(_AppThemeState value, $Res Function(_AppThemeState) _then) = __$AppThemeStateCopyWithImpl;
@override @useResult
$Res call({
 MihuuThemePreset activePreset, MihuuAppearanceMode appearanceMode, MihuuFontFamily fontFamily, bool showNavLabels, Map<MihuuThemePreset, ThemeCustomization> overrides
});




}
/// @nodoc
class __$AppThemeStateCopyWithImpl<$Res>
    implements _$AppThemeStateCopyWith<$Res> {
  __$AppThemeStateCopyWithImpl(this._self, this._then);

  final _AppThemeState _self;
  final $Res Function(_AppThemeState) _then;

/// Create a copy of AppThemeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activePreset = null,Object? appearanceMode = null,Object? fontFamily = null,Object? showNavLabels = null,Object? overrides = null,}) {
  return _then(_AppThemeState(
activePreset: null == activePreset ? _self.activePreset : activePreset // ignore: cast_nullable_to_non_nullable
as MihuuThemePreset,appearanceMode: null == appearanceMode ? _self.appearanceMode : appearanceMode // ignore: cast_nullable_to_non_nullable
as MihuuAppearanceMode,fontFamily: null == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as MihuuFontFamily,showNavLabels: null == showNavLabels ? _self.showNavLabels : showNavLabels // ignore: cast_nullable_to_non_nullable
as bool,overrides: null == overrides ? _self._overrides : overrides // ignore: cast_nullable_to_non_nullable
as Map<MihuuThemePreset, ThemeCustomization>,
  ));
}


}

// dart format on
