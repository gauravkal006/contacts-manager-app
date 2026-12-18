import 'dart:convert';
import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/pending_operation.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../datasources/local/app_database.dart';
import '../datasources/remote/contacts_remote_datasource.dart';
import '../models/contact_dto.dart';

/// Offline-first implementation of [ContactsRepository] backed by Drift and Dio.
class ContactsRepositoryImpl implements ContactsRepository {
  ContactsRepositoryImpl({
    required AppDatabase database,
    required ContactsRemoteDataSource remoteDataSource,
    required this._networkInfo,
    Uuid? uuid,
    this._onMutationQueued,
  })  : _db = database,
        _remote = remoteDataSource,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final ContactsRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final Uuid _uuid;
  final void Function()? _onMutationQueued;

  @override
  Stream<List<Contact>> watchContacts() => _db.watchContacts();

  @override
  Stream<List<Contact>> watchSearchContacts(String query) =>
      _db.watchSearchContacts(query);

  @override
  Stream<Contact?> watchContactById(String localId) =>
      _db.watchContactById(localId);

  @override
  Stream<List<PendingOperation>> watchPendingOperations() =>
      _db.watchPendingOperations();

  @override
  Future<int> fetchNextPage({required int limit, required int skip}) async {
    if (!await _networkInfo.isConnected) {
      throw const NetworkFailure();
    }
    final response = await _remote.fetchContacts(limit: limit, skip: skip);
    final contacts = response.users.map((dto) => dto.toDomain()).toList();
    await _db.upsertContactsFromApi(contacts);
    return response.total;
  }

  @override
  Future<int> refreshContacts({int limit = 20}) {
    return fetchNextPage(limit: limit, skip: 0);
  }

  @override
  Future<void> searchRemoteAndCache(
    String query, {
    bool Function()? isStale,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || !await _networkInfo.isConnected) {
      return;
    }
    final response = await _remote.searchContacts(query: trimmed);
    if (isStale?.call() ?? false) {
      return;
    }
    final contacts = response.users.map((dto) => dto.toDomain()).toList();
    await _db.upsertContactsFromApi(contacts);
  }

  @override
  Future<Contact> createContact({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? company,
    String? jobTitle,
  }) async {
    final now = DateTime.now().toUtc();
    final contact = Contact(
      localId: _uuid.v4(),
      serverId: null,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      company: company?.trim().isEmpty ?? true ? null : company!.trim(),
      jobTitle: jobTitle?.trim().isEmpty ?? true ? null : jobTitle!.trim(),
      syncStatus: SyncStatus.pending,
      hasLocalOverride: true,
      isDeleted: false,
      updatedAt: now,
    );

    await _db.upsertContact(contact);
    await _db.enqueueOperation(
      contactLocalId: contact.localId,
      operationType: OperationType.create,
      payloadJson: jsonEncode(ContactDto.toMutationPayload(contact)),
      createdAt: now,
    );
    _onMutationQueued?.call();
    return contact;
  }

  @override
  Future<Contact> updateContact(Contact contact) async {
    final now = DateTime.now().toUtc();
    final updated = contact.copyWith(
      syncStatus: SyncStatus.pending,
      hasLocalOverride: true,
      updatedAt: now,
    );
    await _db.upsertContact(updated);

    final existingOps = (await _db.getPendingOperations())
        .where((op) => op.contactLocalId == updated.localId)
        .toList();

    final hasPendingCreate =
        existingOps.any((op) => op.operationType == OperationType.create);

    // Coalesce edits on an offline-created contact into a single create op.
    await _db.removeOperationsForContact(updated.localId);
    await _db.enqueueOperation(
      contactLocalId: updated.localId,
      operationType:
          hasPendingCreate ? OperationType.create : OperationType.update,
      payloadJson: jsonEncode(ContactDto.toMutationPayload(updated)),
      createdAt: now,
    );
    _onMutationQueued?.call();

    return updated;
  }

  @override
  Future<void> deleteContact(String localId) async {
    final existing = await _db.getContactByLocalId(localId);
    if (existing == null) {
      throw const NotFoundFailure();
    }

    await _db.removeOperationsForContact(localId);

    if (existing.serverId == null) {
      await _db.hardDeleteContact(localId);
      return;
    }

    final now = DateTime.now().toUtc();
    await _db.softDeleteContact(
      localId,
      syncStatus: SyncStatus.pending,
      updatedAt: now,
    );
    await _db.enqueueOperation(
      contactLocalId: localId,
      operationType: OperationType.delete,
      payloadJson: jsonEncode(<String, dynamic>{'serverId': existing.serverId}),
      createdAt: now,
    );
    _onMutationQueued?.call();
  }

  @override
  Future<void> syncPendingOperations() async {
    if (!await _networkInfo.isConnected) {
      throw const NetworkFailure();
    }

    final operations = await _db.getPendingOperations();
    for (final op in operations) {
      try {
        await _processOperation(op);
        await _db.removeOperation(op.id);
      } on AppFailure catch (failure) {
        final nextRetryCount = op.retryCount + 1;
        final backoffSeconds = min(300, pow(2, nextRetryCount).toInt() * 5);
        await _db.markOperationFailed(
          op.id,
          retryCount: nextRetryCount,
          error: failure.message,
          nextRetryAt:
              DateTime.now().toUtc().add(Duration(seconds: backoffSeconds)),
        );
        final contact = await _db.getContactByLocalId(op.contactLocalId);
        if (contact != null) {
          await _db.upsertContact(
            contact.copyWith(syncStatus: SyncStatus.failed),
          );
        }
        rethrow;
      }
    }
  }

  Future<void> _processOperation(PendingOperation op) async {
    final payload = jsonDecode(op.payloadJson) as Map<String, dynamic>;
    final contact = await _db.getContactByLocalId(op.contactLocalId);

    switch (op.operationType) {
      case OperationType.create:
        final created = await _remote.createContact(payload);
        if (contact != null && !contact.isDeleted) {
          await _db.upsertContact(
            contact.copyWith(
              serverId: created.id,
              syncStatus: SyncStatus.synced,
              hasLocalOverride: true,
            ),
          );
        }
      case OperationType.update:
        final serverId = contact?.serverId;
        if (serverId == null) {
          return;
        }
        await _remote.updateContact(serverId, payload);
        if (contact != null && !contact.isDeleted) {
          await _db.upsertContact(
            contact.copyWith(
              syncStatus: SyncStatus.synced,
              hasLocalOverride: true,
            ),
          );
        }
      case OperationType.delete:
        final serverId =
            (payload['serverId'] as num?)?.toInt() ?? contact?.serverId;
        if (serverId != null) {
          await _remote.deleteContact(serverId);
        }
        if (contact != null) {
          // Keep isDeleted: true as a tombstone so API refreshes never restore it.
          await _db.upsertContact(
            contact.copyWith(
              syncStatus: SyncStatus.synced,
              hasLocalOverride: true,
              isDeleted: true,
            ),
          );
        }
    }
  }
}
