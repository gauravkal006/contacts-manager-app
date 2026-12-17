// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contacts_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContactsResponseDto _$ContactsResponseDtoFromJson(Map<String, dynamic> json) =>
    _ContactsResponseDto(
      users:
          (json['users'] as List<dynamic>?)
              ?.map((e) => ContactDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ContactDto>[],
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ContactsResponseDtoToJson(
  _ContactsResponseDto instance,
) => <String, dynamic>{
  'users': instance.users,
  'total': instance.total,
  'skip': instance.skip,
  'limit': instance.limit,
};
