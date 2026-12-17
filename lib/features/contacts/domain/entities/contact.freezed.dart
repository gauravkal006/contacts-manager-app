// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'contact.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Contact {

 String get localId; int? get serverId; String get firstName; String get lastName; String get email; String get phone; String? get imageUrl; String? get company; String? get jobTitle; SyncStatus get syncStatus; bool get hasLocalOverride; bool get isDeleted; DateTime get updatedAt;
/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactCopyWith<Contact> get copyWith => _$ContactCopyWithImpl<Contact>(this as Contact, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Contact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Contact&&(identical(other.localId, _this.localId) || other.localId == _this.localId)&&(identical(other.serverId, _this.serverId) || other.serverId == _this.serverId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.company, _this.company) || other.company == _this.company)&&(identical(other.jobTitle, _this.jobTitle) || other.jobTitle == _this.jobTitle)&&(identical(other.syncStatus, _this.syncStatus) || other.syncStatus == _this.syncStatus)&&(identical(other.hasLocalOverride, _this.hasLocalOverride) || other.hasLocalOverride == _this.hasLocalOverride)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Contact;
  return Object.hash(runtimeType,_this.localId,_this.serverId,_this.firstName,_this.lastName,_this.email,_this.phone,_this.imageUrl,_this.company,_this.jobTitle,_this.syncStatus,_this.hasLocalOverride,_this.isDeleted,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Contact;
  return 'Contact(localId: ${_this.localId}, serverId: ${_this.serverId}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, phone: ${_this.phone}, imageUrl: ${_this.imageUrl}, company: ${_this.company}, jobTitle: ${_this.jobTitle}, syncStatus: ${_this.syncStatus}, hasLocalOverride: ${_this.hasLocalOverride}, isDeleted: ${_this.isDeleted}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ContactCopyWith<$Res>  {
  factory $ContactCopyWith(Contact value, $Res Function(Contact) _then) = _$ContactCopyWithImpl;
@useResult
$Res call({
 String localId, int? serverId, String firstName, String lastName, String email, String phone, String? imageUrl, String? company, String? jobTitle, SyncStatus syncStatus, bool hasLocalOverride, bool isDeleted, DateTime updatedAt
});




}
/// @nodoc
class _$ContactCopyWithImpl<$Res>
    implements $ContactCopyWith<$Res> {
  _$ContactCopyWithImpl(this._self, this._then);

  final Contact _self;
  final $Res Function(Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? localId = null,Object? serverId = freezed,Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = null,Object? imageUrl = freezed,Object? company = freezed,Object? jobTitle = freezed,Object? syncStatus = null,Object? hasLocalOverride = null,Object? isDeleted = null,Object? updatedAt = null,}) {
  return _then(Contact(
localId: null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,serverId: freezed == serverId ? _self.serverId : serverId // ignore: cast_nullable_to_non_nullable
as int?,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,jobTitle: freezed == jobTitle ? _self.jobTitle : jobTitle // ignore: cast_nullable_to_non_nullable
as String?,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as SyncStatus,hasLocalOverride: null == hasLocalOverride ? _self.hasLocalOverride : hasLocalOverride // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Contact].
extension ContactPatterns on Contact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Contact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Contact value)  $default,){
final _that = this;
switch (_that) {
case _Contact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Contact value)?  $default,){
final _that = this;
switch (_that) {
case _Contact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String localId,  int? serverId,  String firstName,  String lastName,  String email,  String phone,  String? imageUrl,  String? company,  String? jobTitle,  SyncStatus syncStatus,  bool hasLocalOverride,  bool isDeleted,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.localId,_that.serverId,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.company,_that.jobTitle,_that.syncStatus,_that.hasLocalOverride,_that.isDeleted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String localId,  int? serverId,  String firstName,  String lastName,  String email,  String phone,  String? imageUrl,  String? company,  String? jobTitle,  SyncStatus syncStatus,  bool hasLocalOverride,  bool isDeleted,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Contact():
return $default(_that.localId,_that.serverId,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.company,_that.jobTitle,_that.syncStatus,_that.hasLocalOverride,_that.isDeleted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String localId,  int? serverId,  String firstName,  String lastName,  String email,  String phone,  String? imageUrl,  String? company,  String? jobTitle,  SyncStatus syncStatus,  bool hasLocalOverride,  bool isDeleted,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Contact() when $default != null:
return $default(_that.localId,_that.serverId,_that.firstName,_that.lastName,_that.email,_that.phone,_that.imageUrl,_that.company,_that.jobTitle,_that.syncStatus,_that.hasLocalOverride,_that.isDeleted,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Contact extends Contact {
  const _Contact({required this.localId, this.serverId, required this.firstName, required this.lastName, required this.email, required this.phone, this.imageUrl, this.company, this.jobTitle, this.syncStatus = SyncStatus.synced, this.hasLocalOverride = false, this.isDeleted = false, required this.updatedAt}): super._();
  

@override final  String localId;
@override final  int? serverId;
@override final  String firstName;
@override final  String lastName;
@override final  String email;
@override final  String phone;
@override final  String? imageUrl;
@override final  String? company;
@override final  String? jobTitle;
@override@JsonKey() final  SyncStatus syncStatus;
@override@JsonKey() final  bool hasLocalOverride;
@override@JsonKey() final  bool isDeleted;
@override final  DateTime updatedAt;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactCopyWith<_Contact> get copyWith => __$ContactCopyWithImpl<_Contact>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Contact&&(identical(other.localId, localId) || other.localId == localId)&&(identical(other.serverId, serverId) || other.serverId == serverId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.company, company) || other.company == company)&&(identical(other.jobTitle, jobTitle) || other.jobTitle == jobTitle)&&(identical(other.syncStatus, syncStatus) || other.syncStatus == syncStatus)&&(identical(other.hasLocalOverride, hasLocalOverride) || other.hasLocalOverride == hasLocalOverride)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,localId,serverId,firstName,lastName,email,phone,imageUrl,company,jobTitle,syncStatus,hasLocalOverride,isDeleted,updatedAt);
}

@override
String toString() {
    return 'Contact(localId: $localId, serverId: $serverId, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, imageUrl: $imageUrl, company: $company, jobTitle: $jobTitle, syncStatus: $syncStatus, hasLocalOverride: $hasLocalOverride, isDeleted: $isDeleted, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ContactCopyWith<$Res> implements $ContactCopyWith<$Res> {
  factory _$ContactCopyWith(_Contact value, $Res Function(_Contact) _then) = __$ContactCopyWithImpl;
@override @useResult
$Res call({
 String localId, int? serverId, String firstName, String lastName, String email, String phone, String? imageUrl, String? company, String? jobTitle, SyncStatus syncStatus, bool hasLocalOverride, bool isDeleted, DateTime updatedAt
});




}
/// @nodoc
class __$ContactCopyWithImpl<$Res>
    implements _$ContactCopyWith<$Res> {
  __$ContactCopyWithImpl(this._self, this._then);

  final _Contact _self;
  final $Res Function(_Contact) _then;

/// Create a copy of Contact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? localId = null,Object? serverId = freezed,Object? firstName = null,Object? lastName = null,Object? email = null,Object? phone = null,Object? imageUrl = freezed,Object? company = freezed,Object? jobTitle = freezed,Object? syncStatus = null,Object? hasLocalOverride = null,Object? isDeleted = null,Object? updatedAt = null,}) {
  return _then(_Contact(
localId: null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,serverId: freezed == serverId ? _self.serverId : serverId // ignore: cast_nullable_to_non_nullable
as int?,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,jobTitle: freezed == jobTitle ? _self.jobTitle : jobTitle // ignore: cast_nullable_to_non_nullable
as String?,syncStatus: null == syncStatus ? _self.syncStatus : syncStatus // ignore: cast_nullable_to_non_nullable
as SyncStatus,hasLocalOverride: null == hasLocalOverride ? _self.hasLocalOverride : hasLocalOverride // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
