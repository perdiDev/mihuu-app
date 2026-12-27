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

 int get id; String get title; int get amount; TransactionKind get type; TransactionNature get nature; int get categoryId; int get cardId; DateTime get occurredAt; String? get note; String? get tag; String? get transferGroupId; String? get imagePath; String? get mood; bool get isWorthIt; bool get isPinned; String? get postPurchaseRating; DateTime? get deletedAt; DateTime get createdAt; String? get categoryName; String? get categoryIconKey; int? get categoryColorHex; String? get cardName; String? get cardIconKey; int? get cardColorHex; List<TransactionSplitEntity> get splits;
/// Create a copy of TransactionEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionEntityCopyWith<TransactionEntity> get copyWith => _$TransactionEntityCopyWithImpl<TransactionEntity>(this as TransactionEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.nature, _this.nature) || other.nature == _this.nature)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.cardId, _this.cardId) || other.cardId == _this.cardId)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.transferGroupId, _this.transferGroupId) || other.transferGroupId == _this.transferGroupId)&&(identical(other.imagePath, _this.imagePath) || other.imagePath == _this.imagePath)&&(identical(other.mood, _this.mood) || other.mood == _this.mood)&&(identical(other.isWorthIt, _this.isWorthIt) || other.isWorthIt == _this.isWorthIt)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned)&&(identical(other.postPurchaseRating, _this.postPurchaseRating) || other.postPurchaseRating == _this.postPurchaseRating)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryIconKey, _this.categoryIconKey) || other.categoryIconKey == _this.categoryIconKey)&&(identical(other.categoryColorHex, _this.categoryColorHex) || other.categoryColorHex == _this.categoryColorHex)&&(identical(other.cardName, _this.cardName) || other.cardName == _this.cardName)&&(identical(other.cardIconKey, _this.cardIconKey) || other.cardIconKey == _this.cardIconKey)&&(identical(other.cardColorHex, _this.cardColorHex) || other.cardColorHex == _this.cardColorHex)&&const DeepCollectionEquality().equals(other.splits, _this.splits));
}


@override
int get hashCode {
  final _this = this as TransactionEntity;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.amount,_this.type,_this.nature,_this.categoryId,_this.cardId,_this.occurredAt,_this.note,_this.tag,_this.transferGroupId,_this.imagePath,_this.mood,_this.isWorthIt,_this.isPinned,_this.postPurchaseRating,_this.deletedAt,_this.createdAt,_this.categoryName,_this.categoryIconKey,_this.categoryColorHex,_this.cardName,_this.cardIconKey,_this.cardColorHex,const DeepCollectionEquality().hash(_this.splits)]);
}

@override
String toString() {
  final _this = this as TransactionEntity;
  return 'TransactionEntity(id: ${_this.id}, title: ${_this.title}, amount: ${_this.amount}, type: ${_this.type}, nature: ${_this.nature}, categoryId: ${_this.categoryId}, cardId: ${_this.cardId}, occurredAt: ${_this.occurredAt}, note: ${_this.note}, tag: ${_this.tag}, transferGroupId: ${_this.transferGroupId}, imagePath: ${_this.imagePath}, mood: ${_this.mood}, isWorthIt: ${_this.isWorthIt}, isPinned: ${_this.isPinned}, postPurchaseRating: ${_this.postPurchaseRating}, deletedAt: ${_this.deletedAt}, createdAt: ${_this.createdAt}, categoryName: ${_this.categoryName}, categoryIconKey: ${_this.categoryIconKey}, categoryColorHex: ${_this.categoryColorHex}, cardName: ${_this.cardName}, cardIconKey: ${_this.cardIconKey}, cardColorHex: ${_this.cardColorHex}, splits: ${_this.splits})';
}


}

/// @nodoc
abstract mixin class $TransactionEntityCopyWith<$Res>  {
  factory $TransactionEntityCopyWith(TransactionEntity value, $Res Function(TransactionEntity) _then) = _$TransactionEntityCopyWithImpl;
@useResult
$Res call({
 int id, String title, int amount, TransactionKind type, TransactionNature nature, int categoryId, int cardId, DateTime occurredAt, String? note, String? tag, String? transferGroupId, String? imagePath, String? mood, bool isWorthIt, bool isPinned, String? postPurchaseRating, DateTime? deletedAt, DateTime createdAt, String? categoryName, String? categoryIconKey, int? categoryColorHex, String? cardName, String? cardIconKey, int? cardColorHex, List<TransactionSplitEntity> splits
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? amount = null,Object? type = null,Object? nature = null,Object? categoryId = null,Object? cardId = null,Object? occurredAt = null,Object? note = freezed,Object? tag = freezed,Object? transferGroupId = freezed,Object? imagePath = freezed,Object? mood = freezed,Object? isWorthIt = null,Object? isPinned = null,Object? postPurchaseRating = freezed,Object? deletedAt = freezed,Object? createdAt = null,Object? categoryName = freezed,Object? categoryIconKey = freezed,Object? categoryColorHex = freezed,Object? cardName = freezed,Object? cardIconKey = freezed,Object? cardColorHex = freezed,Object? splits = null,}) {
  return _then(TransactionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionKind,nature: null == nature ? _self.nature : nature // ignore: cast_nullable_to_non_nullable
as TransactionNature,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,cardId: null == cardId ? _self.cardId : cardId // ignore: cast_nullable_to_non_nullable
as int,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,transferGroupId: freezed == transferGroupId ? _self.transferGroupId : transferGroupId // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String?,isWorthIt: null == isWorthIt ? _self.isWorthIt : isWorthIt // ignore: cast_nullable_to_non_nullable
as bool,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,postPurchaseRating: freezed == postPurchaseRating ? _self.postPurchaseRating : postPurchaseRating // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryIconKey: freezed == categoryIconKey ? _self.categoryIconKey : categoryIconKey // ignore: cast_nullable_to_non_nullable
as String?,categoryColorHex: freezed == categoryColorHex ? _self.categoryColorHex : categoryColorHex // ignore: cast_nullable_to_non_nullable
as int?,cardName: freezed == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String?,cardIconKey: freezed == cardIconKey ? _self.cardIconKey : cardIconKey // ignore: cast_nullable_to_non_nullable
as String?,cardColorHex: freezed == cardColorHex ? _self.cardColorHex : cardColorHex // ignore: cast_nullable_to_non_nullable
as int?,splits: null == splits ? _self.splits : splits // ignore: cast_nullable_to_non_nullable
as List<TransactionSplitEntity>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  int amount,  TransactionKind type,  TransactionNature nature,  int categoryId,  int cardId,  DateTime occurredAt,  String? note,  String? tag,  String? transferGroupId,  String? imagePath,  String? mood,  bool isWorthIt,  bool isPinned,  String? postPurchaseRating,  DateTime? deletedAt,  DateTime createdAt,  String? categoryName,  String? categoryIconKey,  int? categoryColorHex,  String? cardName,  String? cardIconKey,  int? cardColorHex,  List<TransactionSplitEntity> splits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionEntity() when $default != null:
return $default(_that.id,_that.title,_that.amount,_that.type,_that.nature,_that.categoryId,_that.cardId,_that.occurredAt,_that.note,_that.tag,_that.transferGroupId,_that.imagePath,_that.mood,_that.isWorthIt,_that.isPinned,_that.postPurchaseRating,_that.deletedAt,_that.createdAt,_that.categoryName,_that.categoryIconKey,_that.categoryColorHex,_that.cardName,_that.cardIconKey,_that.cardColorHex,_that.splits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  int amount,  TransactionKind type,  TransactionNature nature,  int categoryId,  int cardId,  DateTime occurredAt,  String? note,  String? tag,  String? transferGroupId,  String? imagePath,  String? mood,  bool isWorthIt,  bool isPinned,  String? postPurchaseRating,  DateTime? deletedAt,  DateTime createdAt,  String? categoryName,  String? categoryIconKey,  int? categoryColorHex,  String? cardName,  String? cardIconKey,  int? cardColorHex,  List<TransactionSplitEntity> splits)  $default,) {final _that = this;
switch (_that) {
case _TransactionEntity():
return $default(_that.id,_that.title,_that.amount,_that.type,_that.nature,_that.categoryId,_that.cardId,_that.occurredAt,_that.note,_that.tag,_that.transferGroupId,_that.imagePath,_that.mood,_that.isWorthIt,_that.isPinned,_that.postPurchaseRating,_that.deletedAt,_that.createdAt,_that.categoryName,_that.categoryIconKey,_that.categoryColorHex,_that.cardName,_that.cardIconKey,_that.cardColorHex,_that.splits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  int amount,  TransactionKind type,  TransactionNature nature,  int categoryId,  int cardId,  DateTime occurredAt,  String? note,  String? tag,  String? transferGroupId,  String? imagePath,  String? mood,  bool isWorthIt,  bool isPinned,  String? postPurchaseRating,  DateTime? deletedAt,  DateTime createdAt,  String? categoryName,  String? categoryIconKey,  int? categoryColorHex,  String? cardName,  String? cardIconKey,  int? cardColorHex,  List<TransactionSplitEntity> splits)?  $default,) {final _that = this;
switch (_that) {
case _TransactionEntity() when $default != null:
return $default(_that.id,_that.title,_that.amount,_that.type,_that.nature,_that.categoryId,_that.cardId,_that.occurredAt,_that.note,_that.tag,_that.transferGroupId,_that.imagePath,_that.mood,_that.isWorthIt,_that.isPinned,_that.postPurchaseRating,_that.deletedAt,_that.createdAt,_that.categoryName,_that.categoryIconKey,_that.categoryColorHex,_that.cardName,_that.cardIconKey,_that.cardColorHex,_that.splits);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionEntity implements TransactionEntity {
  const _TransactionEntity({required this.id, required this.title, required this.amount, required this.type, this.nature = TransactionNature.regular, required this.categoryId, required this.cardId, required this.occurredAt, this.note, this.tag, this.transferGroupId, this.imagePath, this.mood, this.isWorthIt = false, this.isPinned = false, this.postPurchaseRating, this.deletedAt, required this.createdAt, this.categoryName, this.categoryIconKey, this.categoryColorHex, this.cardName, this.cardIconKey, this.cardColorHex,  List<TransactionSplitEntity> splits = const <TransactionSplitEntity>[]}): _splits = splits;
  

@override final  int id;
@override final  String title;
@override final  int amount;
@override final  TransactionKind type;
@override@JsonKey() final  TransactionNature nature;
@override final  int categoryId;
@override final  int cardId;
@override final  DateTime occurredAt;
@override final  String? note;
@override final  String? tag;
@override final  String? transferGroupId;
@override final  String? imagePath;
@override final  String? mood;
@override@JsonKey() final  bool isWorthIt;
@override@JsonKey() final  bool isPinned;
@override final  String? postPurchaseRating;
@override final  DateTime? deletedAt;
@override final  DateTime createdAt;
@override final  String? categoryName;
@override final  String? categoryIconKey;
@override final  int? categoryColorHex;
@override final  String? cardName;
@override final  String? cardIconKey;
@override final  int? cardColorHex;
 final  List<TransactionSplitEntity> _splits;
@override@JsonKey() List<TransactionSplitEntity> get splits {
  if (_splits is EqualUnmodifiableListView) return _splits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_splits);
}


/// Create a copy of TransactionEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionEntityCopyWith<_TransactionEntity> get copyWith => __$TransactionEntityCopyWithImpl<_TransactionEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.type, type) || other.type == type)&&(identical(other.nature, nature) || other.nature == nature)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.cardId, cardId) || other.cardId == cardId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.transferGroupId, transferGroupId) || other.transferGroupId == transferGroupId)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.isWorthIt, isWorthIt) || other.isWorthIt == isWorthIt)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.postPurchaseRating, postPurchaseRating) || other.postPurchaseRating == postPurchaseRating)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIconKey, categoryIconKey) || other.categoryIconKey == categoryIconKey)&&(identical(other.categoryColorHex, categoryColorHex) || other.categoryColorHex == categoryColorHex)&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.cardIconKey, cardIconKey) || other.cardIconKey == cardIconKey)&&(identical(other.cardColorHex, cardColorHex) || other.cardColorHex == cardColorHex)&&const DeepCollectionEquality().equals(other.splits, _splits));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,amount,type,nature,categoryId,cardId,occurredAt,note,tag,transferGroupId,imagePath,mood,isWorthIt,isPinned,postPurchaseRating,deletedAt,createdAt,categoryName,categoryIconKey,categoryColorHex,cardName,cardIconKey,cardColorHex,const DeepCollectionEquality().hash(_splits)]);
}

@override
String toString() {
    return 'TransactionEntity(id: $id, title: $title, amount: $amount, type: $type, nature: $nature, categoryId: $categoryId, cardId: $cardId, occurredAt: $occurredAt, note: $note, tag: $tag, transferGroupId: $transferGroupId, imagePath: $imagePath, mood: $mood, isWorthIt: $isWorthIt, isPinned: $isPinned, postPurchaseRating: $postPurchaseRating, deletedAt: $deletedAt, createdAt: $createdAt, categoryName: $categoryName, categoryIconKey: $categoryIconKey, categoryColorHex: $categoryColorHex, cardName: $cardName, cardIconKey: $cardIconKey, cardColorHex: $cardColorHex, splits: $splits)';
}


}

/// @nodoc
abstract mixin class _$TransactionEntityCopyWith<$Res> implements $TransactionEntityCopyWith<$Res> {
  factory _$TransactionEntityCopyWith(_TransactionEntity value, $Res Function(_TransactionEntity) _then) = __$TransactionEntityCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, int amount, TransactionKind type, TransactionNature nature, int categoryId, int cardId, DateTime occurredAt, String? note, String? tag, String? transferGroupId, String? imagePath, String? mood, bool isWorthIt, bool isPinned, String? postPurchaseRating, DateTime? deletedAt, DateTime createdAt, String? categoryName, String? categoryIconKey, int? categoryColorHex, String? cardName, String? cardIconKey, int? cardColorHex, List<TransactionSplitEntity> splits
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? amount = null,Object? type = null,Object? nature = null,Object? categoryId = null,Object? cardId = null,Object? occurredAt = null,Object? note = freezed,Object? tag = freezed,Object? transferGroupId = freezed,Object? imagePath = freezed,Object? mood = freezed,Object? isWorthIt = null,Object? isPinned = null,Object? postPurchaseRating = freezed,Object? deletedAt = freezed,Object? createdAt = null,Object? categoryName = freezed,Object? categoryIconKey = freezed,Object? categoryColorHex = freezed,Object? cardName = freezed,Object? cardIconKey = freezed,Object? cardColorHex = freezed,Object? splits = null,}) {
  return _then(_TransactionEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionKind,nature: null == nature ? _self.nature : nature // ignore: cast_nullable_to_non_nullable
as TransactionNature,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,cardId: null == cardId ? _self.cardId : cardId // ignore: cast_nullable_to_non_nullable
as int,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,transferGroupId: freezed == transferGroupId ? _self.transferGroupId : transferGroupId // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as String?,isWorthIt: null == isWorthIt ? _self.isWorthIt : isWorthIt // ignore: cast_nullable_to_non_nullable
as bool,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,postPurchaseRating: freezed == postPurchaseRating ? _self.postPurchaseRating : postPurchaseRating // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryIconKey: freezed == categoryIconKey ? _self.categoryIconKey : categoryIconKey // ignore: cast_nullable_to_non_nullable
as String?,categoryColorHex: freezed == categoryColorHex ? _self.categoryColorHex : categoryColorHex // ignore: cast_nullable_to_non_nullable
as int?,cardName: freezed == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String?,cardIconKey: freezed == cardIconKey ? _self.cardIconKey : cardIconKey // ignore: cast_nullable_to_non_nullable
as String?,cardColorHex: freezed == cardColorHex ? _self.cardColorHex : cardColorHex // ignore: cast_nullable_to_non_nullable
as int?,splits: null == splits ? _self._splits : splits // ignore: cast_nullable_to_non_nullable
as List<TransactionSplitEntity>,
  ));
}


}

// dart format on
