// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransactionEntity {

 int get id; String get title; int get amount; TransactionKind get type; int get categoryId; DateTime get occurredAt; String? get note; DateTime get createdAt; String? get categoryName; String? get categoryIconKey; int? get categoryColorHex;
/// Create a copy of TransactionEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionEntityCopyWith<TransactionEntity> get copyWith => _$TransactionEntityCopyWithImpl<TransactionEntity>(this as TransactionEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryIconKey, _this.categoryIconKey) || other.categoryIconKey == _this.categoryIconKey)&&(identical(other.categoryColorHex, _this.categoryColorHex) || other.categoryColorHex == _this.categoryColorHex));
}


@override
int get hashCode {
  final _this = this as TransactionEntity;
  return Object.hash(runtimeType,_this.id,_this.title,_this.amount,_this.type,_this.categoryId,_this.occurredAt,_this.note,_this.createdAt,_this.categoryName,_this.categoryIconKey,_this.categoryColorHex);
}

@override
String toString() {
  final _this = this as TransactionEntity;
  return 'TransactionEntity(id: ${_this.id}, title: ${_this.title}, amount: ${_this.amount}, type: ${_this.type}, categoryId: ${_this.categoryId}, occurredAt: ${_this.occurredAt}, note: ${_this.note}, createdAt: ${_this.createdAt}, categoryName: ${_this.categoryName}, categoryIconKey: ${_this.categoryIconKey}, categoryColorHex: ${_this.categoryColorHex})';
}


}

/// @nodoc
abstract mixin class $TransactionEntityCopyWith<$Res>  {
  factory $TransactionEntityCopyWith(TransactionEntity value, $Res Function(TransactionEntity) _then) = _$TransactionEntityCopyWithImpl;
@useResult
$Res call({
 int id, String title, int amount, TransactionKind type, int categoryId, DateTime occurredAt, String? note, DateTime createdAt, String? categoryName, String? categoryIconKey, int? categoryColorHex
});




}
/// @nodoc
class _$TransactionEntityCopyWithImpl<$Res>
    implements $TransactionEntityCopyWith<$Res> {
  _$TransactionEntityCopyWithImpl(this._self, this._then);

  final TransactionEntity _self;
  final $Res Function(TransactionEntity) _then;

/// Create a copy of TransactionEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? amount = null,Object? type = null,Object? categoryId = null,Object? occurredAt = null,Object? note = freezed,Object? createdAt = null,Object? categoryName = freezed,Object? categoryIconKey = freezed,Object? categoryColorHex = freezed,}) {
  return _then(TransactionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionKind,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryIconKey: freezed == categoryIconKey ? _self.categoryIconKey : categoryIconKey // ignore: cast_nullable_to_non_nullable
as String?,categoryColorHex: freezed == categoryColorHex ? _self.categoryColorHex : categoryColorHex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionEntity].
extension TransactionEntityPatterns on TransactionEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionEntity value)  $default,){
final _that = this;
switch (_that) {
case _TransactionEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionEntity value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  int amount,  TransactionKind type,  int categoryId,  DateTime occurredAt,  String? note,  DateTime createdAt,  String? categoryName,  String? categoryIconKey,  int? categoryColorHex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionEntity() when $default != null:
return $default(_that.id,_that.title,_that.amount,_that.type,_that.categoryId,_that.occurredAt,_that.note,_that.createdAt,_that.categoryName,_that.categoryIconKey,_that.categoryColorHex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  int amount,  TransactionKind type,  int categoryId,  DateTime occurredAt,  String? note,  DateTime createdAt,  String? categoryName,  String? categoryIconKey,  int? categoryColorHex)  $default,) {final _that = this;
switch (_that) {
case _TransactionEntity():
return $default(_that.id,_that.title,_that.amount,_that.type,_that.categoryId,_that.occurredAt,_that.note,_that.createdAt,_that.categoryName,_that.categoryIconKey,_that.categoryColorHex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  int amount,  TransactionKind type,  int categoryId,  DateTime occurredAt,  String? note,  DateTime createdAt,  String? categoryName,  String? categoryIconKey,  int? categoryColorHex)?  $default,) {final _that = this;
switch (_that) {
case _TransactionEntity() when $default != null:
return $default(_that.id,_that.title,_that.amount,_that.type,_that.categoryId,_that.occurredAt,_that.note,_that.createdAt,_that.categoryName,_that.categoryIconKey,_that.categoryColorHex);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionEntity implements TransactionEntity {
  const _TransactionEntity({required this.id, required this.title, required this.amount, required this.type, required this.categoryId, required this.occurredAt, this.note, required this.createdAt, this.categoryName, this.categoryIconKey, this.categoryColorHex});
  

@override final  int id;
@override final  String title;
@override final  int amount;
@override final  TransactionKind type;
@override final  int categoryId;
@override final  DateTime occurredAt;
@override final  String? note;
@override final  DateTime createdAt;
@override final  String? categoryName;
@override final  String? categoryIconKey;
@override final  int? categoryColorHex;

/// Create a copy of TransactionEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionEntityCopyWith<_TransactionEntity> get copyWith => __$TransactionEntityCopyWithImpl<_TransactionEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.type, type) || other.type == type)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIconKey, categoryIconKey) || other.categoryIconKey == categoryIconKey)&&(identical(other.categoryColorHex, categoryColorHex) || other.categoryColorHex == categoryColorHex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,amount,type,categoryId,occurredAt,note,createdAt,categoryName,categoryIconKey,categoryColorHex);
}

@override
String toString() {
    return 'TransactionEntity(id: $id, title: $title, amount: $amount, type: $type, categoryId: $categoryId, occurredAt: $occurredAt, note: $note, createdAt: $createdAt, categoryName: $categoryName, categoryIconKey: $categoryIconKey, categoryColorHex: $categoryColorHex)';
}


}

/// @nodoc
abstract mixin class _$TransactionEntityCopyWith<$Res> implements $TransactionEntityCopyWith<$Res> {
  factory _$TransactionEntityCopyWith(_TransactionEntity value, $Res Function(_TransactionEntity) _then) = __$TransactionEntityCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, int amount, TransactionKind type, int categoryId, DateTime occurredAt, String? note, DateTime createdAt, String? categoryName, String? categoryIconKey, int? categoryColorHex
});




}
/// @nodoc
class __$TransactionEntityCopyWithImpl<$Res>
    implements _$TransactionEntityCopyWith<$Res> {
  __$TransactionEntityCopyWithImpl(this._self, this._then);

  final _TransactionEntity _self;
  final $Res Function(_TransactionEntity) _then;

/// Create a copy of TransactionEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? amount = null,Object? type = null,Object? categoryId = null,Object? occurredAt = null,Object? note = freezed,Object? createdAt = null,Object? categoryName = freezed,Object? categoryIconKey = freezed,Object? categoryColorHex = freezed,}) {
  return _then(_TransactionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionKind,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryIconKey: freezed == categoryIconKey ? _self.categoryIconKey : categoryIconKey // ignore: cast_nullable_to_non_nullable
as String?,categoryColorHex: freezed == categoryColorHex ? _self.categoryColorHex : categoryColorHex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
