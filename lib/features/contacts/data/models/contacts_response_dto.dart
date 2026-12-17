import 'package:freezed_annotation/freezed_annotation.dart';

import 'contact_dto.dart';

part 'contacts_response_dto.freezed.dart';
part 'contacts_response_dto.g.dart';

/// Paginated response wrapper from DummyJSON `/users` and `/users/search`.
@freezed
abstract class ContactsResponseDto with _$ContactsResponseDto {
  const factory ContactsResponseDto({
    @Default(<ContactDto>[]) List<ContactDto> users,
    @Default(0) int total,
    @Default(0) int skip,
    @Default(0) int limit,
  }) = _ContactsResponseDto;

  factory ContactsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ContactsResponseDtoFromJson(json);
}
