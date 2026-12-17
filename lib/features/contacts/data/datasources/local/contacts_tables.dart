import 'package:drift/drift.dart';

import '../../../domain/entities/pending_operation.dart';
import '../../../domain/entities/sync_status.dart';

/// Local SQLite table for contacts with local ID, nullable server ID,
/// sync status, and soft-delete tracking.
@DataClassName('ContactRow')
class ContactsTable extends Table {
  TextColumn get localId => text()();

  IntColumn get serverId => integer().nullable()();

  TextColumn get firstName => text()();

  TextColumn get lastName => text()();

  TextColumn get email => text()();

  TextColumn get phone => text()();

  TextColumn get imageUrl => text().nullable()();

  TextColumn get company => text().nullable()();

  TextColumn get jobTitle => text().nullable()();

  TextColumn get syncStatus =>
      textEnum<SyncStatus>().withDefault(Constant(SyncStatus.synced.name))();

  BoolColumn get hasLocalOverride =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {localId};
}

/// Queue of offline mutations waiting to be synchronized with the API.
@DataClassName('PendingOperationRow')
class PendingOperationsTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get contactLocalId => text()();

  TextColumn get operationType => textEnum<OperationType>()();

  TextColumn get payloadJson => text()();

  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  TextColumn get lastError => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get nextRetryAt => dateTime().nullable()();
}
