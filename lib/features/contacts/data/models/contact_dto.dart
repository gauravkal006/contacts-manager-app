import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_status.dart';

part 'contact_dto.freezed.dart';
part 'contact_dto.g.dart';

/// Nested company object returned by DummyJSON `/users`.
@freezed
abstract class CompanyDto with _$CompanyDto {
  const factory CompanyDto({
    String? name,
    String? title,
  }) = _CompanyDto;

  factory CompanyDto.fromJson(Map<String, dynamic> json) =>
      _$CompanyDtoFromJson(json);
}

/// Data transfer object for a user returned by `https://dummyjson.com/users`.
@freezed
abstract class ContactDto with _$ContactDto {
  const ContactDto._();

  const factory ContactDto({
    required int id,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String email,
    @Default('') String phone,
    String? image,
    CompanyDto? company,
  }) = _ContactDto;

  factory ContactDto.fromJson(Map<String, dynamic> json) =>
      _$ContactDtoFromJson(json);

  /// Converts this API DTO into a domain [Contact].
  Contact toDomain({
    String? localId,
    SyncStatus syncStatus = SyncStatus.synced,
    DateTime? updatedAt,
  }) {
    return Contact(
      localId: localId ?? 'srv_$id',
      serverId: id,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      imageUrl: image,
      company: company?.name,
      jobTitle: company?.title,
      syncStatus: syncStatus,
      isDeleted: false,
      updatedAt: updatedAt ?? DateTime.now().toUtc(),
    );
  }

  /// Builds a JSON payload map for DummyJSON create/update endpoints.
  static Map<String, dynamic> toMutationPayload(Contact contact) {
    return <String, dynamic>{
      'firstName': contact.firstName,
      'lastName': contact.lastName,
      'email': contact.email,
      'phone': contact.phone,
      if (contact.company != null || contact.jobTitle != null)
        'company': <String, dynamic>{
          if (contact.company != null) 'name': contact.company,
          if (contact.jobTitle != null) 'title': contact.jobTitle,
        },
    };
  }
}
