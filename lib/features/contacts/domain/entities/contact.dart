import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_status.dart';

part 'contact.freezed.dart';

/// Domain entity representing a contact in the offline-first local store.
@freezed
abstract class Contact with _$Contact {
  const Contact._();

  const factory Contact({
    required String localId,
    int? serverId,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? imageUrl,
    String? company,
    String? jobTitle,
    @Default(SyncStatus.synced) SyncStatus syncStatus,
    @Default(false) bool hasLocalOverride,
    @Default(false) bool isDeleted,
    required DateTime updatedAt,
  }) = _Contact;

  /// Returns the formatted display name, trimming extra whitespace.
  String get fullName => '$firstName $lastName'.trim();

  /// Returns up to two uppercase initials for avatar fallbacks.
  String get initials {
    final first = firstName.trim();
    final last = lastName.trim();
    final buffer = StringBuffer();
    if (first.isNotEmpty) buffer.write(first[0].toUpperCase());
    if (last.isNotEmpty) buffer.write(last[0].toUpperCase());
    return buffer.isEmpty ? '?' : buffer.toString();
  }
}
