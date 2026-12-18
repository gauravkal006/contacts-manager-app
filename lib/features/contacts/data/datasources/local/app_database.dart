import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../../domain/entities/contact.dart';
import '../../../domain/entities/pending_operation.dart';
import '../../../domain/entities/sync_status.dart';
import 'contacts_tables.dart';

part 'app_database.g.dart';

/// Drift SQLite database storing contacts and the offline sync queue.
@DriftDatabase(tables: [ContactsTable, PendingOperationsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'contacts_manager_db');
  }

  // ---------------------------------------------------------------------------
  // Contacts queries & mutations
  // ---------------------------------------------------------------------------

  /// Watches all non-deleted contacts sorted alphabetically by name.
  Stream<List<Contact>> watchContacts() {
    final query = select(contactsTable)
      ..where((t) => t.isDeleted.equals(false))
      ..orderBy([
        (t) => OrderingTerm.asc(t.firstName),
        (t) => OrderingTerm.asc(t.lastName),
      ]);
    return query.watch().map((rows) => rows.map(_mapContactRow).toList());
  }

  /// Watches non-deleted contacts matching [rawQuery] by name or email.
  Stream<List<Contact>> watchSearchContacts(String rawQuery) {
    final trimmed = rawQuery.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return watchContacts();
    }
    final pattern = '%${_escapeLike(trimmed)}%';
    final query = select(contactsTable)
      ..where((t) {
        final fullNameExpr =
            t.firstName.lower() + const Constant(' ') + t.lastName.lower();
        return t.isDeleted.equals(false) &
            (t.firstName.lower().like(pattern) |
                t.lastName.lower().like(pattern) |
                t.email.lower().like(pattern) |
                fullNameExpr.like(pattern));
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.firstName),
        (t) => OrderingTerm.asc(t.lastName),
      ]);
    return query.watch().map((rows) => rows.map(_mapContactRow).toList());
  }

  /// Watches a single contact by [localId], returning null if missing or deleted.
  Stream<Contact?> watchContactById(String localId) {
    final query = select(contactsTable)
      ..where((t) => t.localId.equals(localId) & t.isDeleted.equals(false));
    return query.watchSingleOrNull().map(
          (row) => row == null ? null : _mapContactRow(row),
        );
  }

  /// Fetches a contact by [localId] regardless of [isDeleted] status.
  Future<Contact?> getContactByLocalId(String localId) async {
    final row = await (select(contactsTable)
          ..where((t) => t.localId.equals(localId)))
        .getSingleOrNull();
    return row == null ? null : _mapContactRow(row);
  }

  /// Fetches a contact by [serverId] regardless of [isDeleted] status.
  Future<Contact?> getContactByServerId(int serverId) async {
    final row = await (select(contactsTable)
          ..where((t) => t.serverId.equals(serverId))
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _mapContactRow(row);
  }

  /// Returns the number of visible (non-deleted) contacts in the database.
  Future<int> countVisibleContacts() async {
    final countExp = contactsTable.localId.count();
    final query = selectOnly(contactsTable)
      ..addColumns([countExp])
      ..where(contactsTable.isDeleted.equals(false));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Inserts or updates a single [contact].
  Future<void> upsertContact(Contact contact) {
    return into(contactsTable).insertOnConflictUpdate(_toCompanion(contact));
  }

  /// Upserts contacts fetched from the remote API without overwriting unsynced
  /// local edits, locally overridden contacts, or restoring deleted rows.
  Future<void> upsertContactsFromApi(List<Contact> remoteContacts) async {
    await transaction(() async {
      for (final remote in remoteContacts) {
        final existingByLocal = await getContactByLocalId(remote.localId);
        final existing = existingByLocal ??
            (remote.serverId != null
                ? await getContactByServerId(remote.serverId!)
                : null);

        if (existing != null &&
            (existing.syncStatus != SyncStatus.synced ||
                existing.hasLocalOverride ||
                existing.isDeleted)) {
          continue;
        }

        final target = existing != null
            ? remote.copyWith(localId: existing.localId)
            : remote;
        await into(contactsTable).insertOnConflictUpdate(_toCompanion(target));
      }
    });
  }

  /// Marks a contact as soft-deleted locally while awaiting server sync.
  Future<void> softDeleteContact(
    String localId, {
    SyncStatus syncStatus = SyncStatus.pending,
    DateTime? updatedAt,
  }) {
    return (update(contactsTable)..where((t) => t.localId.equals(localId)))
        .write(
      ContactsTableCompanion(
        isDeleted: const Value(true),
        syncStatus: Value(syncStatus),
        updatedAt: Value(updatedAt ?? DateTime.now().toUtc()),
      ),
    );
  }

  /// Permanently removes a contact row from the local database.
  Future<void> hardDeleteContact(String localId) {
    return (delete(contactsTable)..where((t) => t.localId.equals(localId))).go();
  }

  // ---------------------------------------------------------------------------
  // Pending operations queue
  // ---------------------------------------------------------------------------

  /// Enqueues an offline mutation for background synchronization.
  Future<int> enqueueOperation({
    required String contactLocalId,
    required OperationType operationType,
    required String payloadJson,
    DateTime? createdAt,
  }) {
    return into(pendingOperationsTable).insert(
      PendingOperationsTableCompanion.insert(
        contactLocalId: contactLocalId,
        operationType: operationType,
        payloadJson: payloadJson,
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  /// Watches all pending operations ordered oldest-first.
  Stream<List<PendingOperation>> watchPendingOperations() {
    final query = select(pendingOperationsTable)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch().map((rows) => rows.map(_mapOperationRow).toList());
  }

  /// Returns all queued operations ordered oldest-first.
  Future<List<PendingOperation>> getPendingOperations() async {
    final query = select(pendingOperationsTable)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    final rows = await query.get();
    return rows.map(_mapOperationRow).toList();
  }

  /// Updates retry metadata after a sync attempt fails.
  Future<void> markOperationFailed(
    int id, {
    required int retryCount,
    required String error,
    required DateTime nextRetryAt,
  }) {
    return (update(pendingOperationsTable)..where((t) => t.id.equals(id)))
        .write(
      PendingOperationsTableCompanion(
        retryCount: Value(retryCount),
        lastError: Value(error),
        nextRetryAt: Value(nextRetryAt),
      ),
    );
  }

  /// Removes a completed or cancelled operation from the queue.
  Future<void> removeOperation(int id) {
    return (delete(pendingOperationsTable)..where((t) => t.id.equals(id))).go();
  }

  /// Removes all queued operations associated with [contactLocalId].
  Future<void> removeOperationsForContact(String contactLocalId) {
    return (delete(pendingOperationsTable)
          ..where((t) => t.contactLocalId.equals(contactLocalId)))
        .go();
  }

  /// Resets failed operations and failed contacts back to pending for retry.
  Future<void> resetFailedOperations() async {
    await transaction(() async {
      await (update(pendingOperationsTable)
            ..where((t) => t.retryCount.isBiggerThanValue(0)))
          .write(
        const PendingOperationsTableCompanion(
          retryCount: Value(0),
          lastError: Value(null),
          nextRetryAt: Value(null),
        ),
      );
      await (update(contactsTable)
            ..where((t) => t.syncStatus.equals(SyncStatus.failed.name)))
          .write(
        const ContactsTableCompanion(
          syncStatus: Value(SyncStatus.pending),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Mapping & helpers
  // ---------------------------------------------------------------------------

  static Contact _mapContactRow(ContactRow row) {
    return Contact(
      localId: row.localId,
      serverId: row.serverId,
      firstName: row.firstName,
      lastName: row.lastName,
      email: row.email,
      phone: row.phone,
      imageUrl: row.imageUrl,
      company: row.company,
      jobTitle: row.jobTitle,
      syncStatus: row.syncStatus,
      hasLocalOverride: row.hasLocalOverride,
      isDeleted: row.isDeleted,
      updatedAt: row.updatedAt.toUtc(),
    );
  }

  static ContactsTableCompanion _toCompanion(Contact contact) {
    return ContactsTableCompanion(
      localId: Value(contact.localId),
      serverId: Value(contact.serverId),
      firstName: Value(contact.firstName),
      lastName: Value(contact.lastName),
      email: Value(contact.email),
      phone: Value(contact.phone),
      imageUrl: Value(contact.imageUrl),
      company: Value(contact.company),
      jobTitle: Value(contact.jobTitle),
      syncStatus: Value(contact.syncStatus),
      hasLocalOverride: Value(contact.hasLocalOverride),
      isDeleted: Value(contact.isDeleted),
      updatedAt: Value(contact.updatedAt),
    );
  }

  static PendingOperation _mapOperationRow(PendingOperationRow row) {
    return PendingOperation(
      id: row.id,
      contactLocalId: row.contactLocalId,
      operationType: row.operationType,
      payloadJson: row.payloadJson,
      retryCount: row.retryCount,
      lastError: row.lastError,
      createdAt: row.createdAt.toUtc(),
      nextRetryAt: row.nextRetryAt?.toUtc(),
    );
  }

  static String _escapeLike(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }
}
