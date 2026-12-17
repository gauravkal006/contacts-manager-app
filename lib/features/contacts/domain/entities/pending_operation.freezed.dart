// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_operation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingOperation {

 int get id; String get contactLocalId; OperationType get operationType; String get payloadJson; int get retryCount; String? get lastError; DateTime get createdAt; DateTime? get nextRetryAt;
/// Create a copy of PendingOperation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingOperationCopyWith<PendingOperation> get copyWith => _$PendingOperationCopyWithImpl<PendingOperation>(this as PendingOperation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingOperation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingOperation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.contactLocalId, _this.contactLocalId) || other.contactLocalId == _this.contactLocalId)&&(identical(other.operationType, _this.operationType) || other.operationType == _this.operationType)&&(identical(other.payloadJson, _this.payloadJson) || other.payloadJson == _this.payloadJson)&&(identical(other.retryCount, _this.retryCount) || other.retryCount == _this.retryCount)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.nextRetryAt, _this.nextRetryAt) || other.nextRetryAt == _this.nextRetryAt));
}


@override
int get hashCode {
  final _this = this as PendingOperation;
  return Object.hash(runtimeType,_this.id,_this.contactLocalId,_this.operationType,_this.payloadJson,_this.retryCount,_this.lastError,_this.createdAt,_this.nextRetryAt);
}

@override
String toString() {
  final _this = this as PendingOperation;
  return 'PendingOperation(id: ${_this.id}, contactLocalId: ${_this.contactLocalId}, operationType: ${_this.operationType}, payloadJson: ${_this.payloadJson}, retryCount: ${_this.retryCount}, lastError: ${_this.lastError}, createdAt: ${_this.createdAt}, nextRetryAt: ${_this.nextRetryAt})';
}


}

/// @nodoc
abstract mixin class $PendingOperationCopyWith<$Res>  {
  factory $PendingOperationCopyWith(PendingOperation value, $Res Function(PendingOperation) _then) = _$PendingOperationCopyWithImpl;
@useResult
$Res call({
 int id, String contactLocalId, OperationType operationType, String payloadJson, int retryCount, String? lastError, DateTime createdAt, DateTime? nextRetryAt
});




}
/// @nodoc
class _$PendingOperationCopyWithImpl<$Res>
    implements $PendingOperationCopyWith<$Res> {
  _$PendingOperationCopyWithImpl(this._self, this._then);

  final PendingOperation _self;
  final $Res Function(PendingOperation) _then;

/// Create a copy of PendingOperation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? contactLocalId = null,Object? operationType = null,Object? payloadJson = null,Object? retryCount = null,Object? lastError = freezed,Object? createdAt = null,Object? nextRetryAt = freezed,}) {
  return _then(PendingOperation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,contactLocalId: null == contactLocalId ? _self.contactLocalId : contactLocalId // ignore: cast_nullable_to_non_nullable
as String,operationType: null == operationType ? _self.operationType : operationType // ignore: cast_nullable_to_non_nullable
as OperationType,payloadJson: null == payloadJson ? _self.payloadJson : payloadJson // ignore: cast_nullable_to_non_nullable
as String,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,nextRetryAt: freezed == nextRetryAt ? _self.nextRetryAt : nextRetryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingOperation].
extension PendingOperationPatterns on PendingOperation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingOperation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingOperation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingOperation value)  $default,){
final _that = this;
switch (_that) {
case _PendingOperation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingOperation value)?  $default,){
final _that = this;
switch (_that) {
case _PendingOperation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String contactLocalId,  OperationType operationType,  String payloadJson,  int retryCount,  String? lastError,  DateTime createdAt,  DateTime? nextRetryAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingOperation() when $default != null:
return $default(_that.id,_that.contactLocalId,_that.operationType,_that.payloadJson,_that.retryCount,_that.lastError,_that.createdAt,_that.nextRetryAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String contactLocalId,  OperationType operationType,  String payloadJson,  int retryCount,  String? lastError,  DateTime createdAt,  DateTime? nextRetryAt)  $default,) {final _that = this;
switch (_that) {
case _PendingOperation():
return $default(_that.id,_that.contactLocalId,_that.operationType,_that.payloadJson,_that.retryCount,_that.lastError,_that.createdAt,_that.nextRetryAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String contactLocalId,  OperationType operationType,  String payloadJson,  int retryCount,  String? lastError,  DateTime createdAt,  DateTime? nextRetryAt)?  $default,) {final _that = this;
switch (_that) {
case _PendingOperation() when $default != null:
return $default(_that.id,_that.contactLocalId,_that.operationType,_that.payloadJson,_that.retryCount,_that.lastError,_that.createdAt,_that.nextRetryAt);case _:
  return null;

}
}

}

/// @nodoc


class _PendingOperation implements PendingOperation {
  const _PendingOperation({required this.id, required this.contactLocalId, required this.operationType, required this.payloadJson, this.retryCount = 0, this.lastError, required this.createdAt, this.nextRetryAt});
  

@override final  int id;
@override final  String contactLocalId;
@override final  OperationType operationType;
@override final  String payloadJson;
@override@JsonKey() final  int retryCount;
@override final  String? lastError;
@override final  DateTime createdAt;
@override final  DateTime? nextRetryAt;

/// Create a copy of PendingOperation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingOperationCopyWith<_PendingOperation> get copyWith => __$PendingOperationCopyWithImpl<_PendingOperation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingOperation&&(identical(other.id, id) || other.id == id)&&(identical(other.contactLocalId, contactLocalId) || other.contactLocalId == contactLocalId)&&(identical(other.operationType, operationType) || other.operationType == operationType)&&(identical(other.payloadJson, payloadJson) || other.payloadJson == payloadJson)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.nextRetryAt, nextRetryAt) || other.nextRetryAt == nextRetryAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,contactLocalId,operationType,payloadJson,retryCount,lastError,createdAt,nextRetryAt);
}

@override
String toString() {
    return 'PendingOperation(id: $id, contactLocalId: $contactLocalId, operationType: $operationType, payloadJson: $payloadJson, retryCount: $retryCount, lastError: $lastError, createdAt: $createdAt, nextRetryAt: $nextRetryAt)';
}


}

/// @nodoc
abstract mixin class _$PendingOperationCopyWith<$Res> implements $PendingOperationCopyWith<$Res> {
  factory _$PendingOperationCopyWith(_PendingOperation value, $Res Function(_PendingOperation) _then) = __$PendingOperationCopyWithImpl;
@override @useResult
$Res call({
 int id, String contactLocalId, OperationType operationType, String payloadJson, int retryCount, String? lastError, DateTime createdAt, DateTime? nextRetryAt
});




}
/// @nodoc
class __$PendingOperationCopyWithImpl<$Res>
    implements _$PendingOperationCopyWith<$Res> {
  __$PendingOperationCopyWithImpl(this._self, this._then);

  final _PendingOperation _self;
  final $Res Function(_PendingOperation) _then;

/// Create a copy of PendingOperation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? contactLocalId = null,Object? operationType = null,Object? payloadJson = null,Object? retryCount = null,Object? lastError = freezed,Object? createdAt = null,Object? nextRetryAt = freezed,}) {
  return _then(_PendingOperation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,contactLocalId: null == contactLocalId ? _self.contactLocalId : contactLocalId // ignore: cast_nullable_to_non_nullable
as String,operationType: null == operationType ? _self.operationType : operationType // ignore: cast_nullable_to_non_nullable
as OperationType,payloadJson: null == payloadJson ? _self.payloadJson : payloadJson // ignore: cast_nullable_to_non_nullable
as String,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,nextRetryAt: freezed == nextRetryAt ? _self.nextRetryAt : nextRetryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
