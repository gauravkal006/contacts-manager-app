// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contacts_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ContactsResponseDto {

 List<ContactDto> get users; int get total; int get skip; int get limit;
/// Create a copy of ContactsResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactsResponseDtoCopyWith<ContactsResponseDto> get copyWith => _$ContactsResponseDtoCopyWithImpl<ContactsResponseDto>(this as ContactsResponseDto, _$identity);

  /// Serializes this ContactsResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContactsResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactsResponseDto&&const DeepCollectionEquality().equals(other.users, _this.users)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.skip, _this.skip) || other.skip == _this.skip)&&(identical(other.limit, _this.limit) || other.limit == _this.limit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactsResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.users),_this.total,_this.skip,_this.limit);
}

@override
String toString() {
  final _this = this as ContactsResponseDto;
  return 'ContactsResponseDto(users: ${_this.users}, total: ${_this.total}, skip: ${_this.skip}, limit: ${_this.limit})';
}


}

/// @nodoc
abstract mixin class $ContactsResponseDtoCopyWith<$Res>  {
  factory $ContactsResponseDtoCopyWith(ContactsResponseDto value, $Res Function(ContactsResponseDto) _then) = _$ContactsResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<ContactDto> users, int total, int skip, int limit
});




}
/// @nodoc
class _$ContactsResponseDtoCopyWithImpl<$Res>
    implements $ContactsResponseDtoCopyWith<$Res> {
  _$ContactsResponseDtoCopyWithImpl(this._self, this._then);

  final ContactsResponseDto _self;
  final $Res Function(ContactsResponseDto) _then;

/// Create a copy of ContactsResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? users = null,Object? total = null,Object? skip = null,Object? limit = null,}) {
  return _then(ContactsResponseDto(
users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as List<ContactDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,skip: null == skip ? _self.skip : skip // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactsResponseDto].
extension ContactsResponseDtoPatterns on ContactsResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactsResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactsResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactsResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ContactsResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactsResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ContactsResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ContactDto> users,  int total,  int skip,  int limit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactsResponseDto() when $default != null:
return $default(_that.users,_that.total,_that.skip,_that.limit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ContactDto> users,  int total,  int skip,  int limit)  $default,) {final _that = this;
switch (_that) {
case _ContactsResponseDto():
return $default(_that.users,_that.total,_that.skip,_that.limit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ContactDto> users,  int total,  int skip,  int limit)?  $default,) {final _that = this;
switch (_that) {
case _ContactsResponseDto() when $default != null:
return $default(_that.users,_that.total,_that.skip,_that.limit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContactsResponseDto implements ContactsResponseDto {
  const _ContactsResponseDto({ List<ContactDto> users = const <ContactDto>[], this.total = 0, this.skip = 0, this.limit = 0}): _users = users;
  factory _ContactsResponseDto.fromJson(Map<String, dynamic> json) => _$ContactsResponseDtoFromJson(json);

 final  List<ContactDto> _users;
@override@JsonKey() List<ContactDto> get users {
  if (_users is EqualUnmodifiableListView) return _users;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_users);
}

@override@JsonKey() final  int total;
@override@JsonKey() final  int skip;
@override@JsonKey() final  int limit;

/// Create a copy of ContactsResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactsResponseDtoCopyWith<_ContactsResponseDto> get copyWith => __$ContactsResponseDtoCopyWithImpl<_ContactsResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactsResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactsResponseDto&&const DeepCollectionEquality().equals(other.users, _users)&&(identical(other.total, total) || other.total == total)&&(identical(other.skip, skip) || other.skip == skip)&&(identical(other.limit, limit) || other.limit == limit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_users),total,skip,limit);
}

@override
String toString() {
    return 'ContactsResponseDto(users: $users, total: $total, skip: $skip, limit: $limit)';
}


}

/// @nodoc
abstract mixin class _$ContactsResponseDtoCopyWith<$Res> implements $ContactsResponseDtoCopyWith<$Res> {
  factory _$ContactsResponseDtoCopyWith(_ContactsResponseDto value, $Res Function(_ContactsResponseDto) _then) = __$ContactsResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ContactDto> users, int total, int skip, int limit
});




}
/// @nodoc
class __$ContactsResponseDtoCopyWithImpl<$Res>
    implements _$ContactsResponseDtoCopyWith<$Res> {
  __$ContactsResponseDtoCopyWithImpl(this._self, this._then);

  final _ContactsResponseDto _self;
  final $Res Function(_ContactsResponseDto) _then;

/// Create a copy of ContactsResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? users = null,Object? total = null,Object? skip = null,Object? limit = null,}) {
  return _then(_ContactsResponseDto(
users: null == users ? _self._users : users // ignore: cast_nullable_to_non_nullable
as List<ContactDto>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,skip: null == skip ? _self.skip : skip // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
