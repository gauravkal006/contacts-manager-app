import 'package:contacts_manager_app/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/pending_operation.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_status.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Contact makeContact({
    required String localId,
    int? serverId,
    String firstName = 'Alice',
    String lastName = 'Smith',
    String email = 'alice@example.com',
    String phone = '1234567890',
    SyncStatus syncStatus = SyncStatus.synced,
    bool isDeleted = false,
  }) {
    return Contact(
      localId: localId,
      serverId: serverId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }

  group('ContactsTable queries', () {
    test('watchContacts returns non-deleted contacts sorted by name', () async {
      await db.upsertContact(
        makeContact(localId: '2', firstName: 'Zara', lastName: 'Lee'),
      );
      await db.upsertContact(
        makeContact(localId: '1', firstName: 'Aaron', lastName: 'Cole'),
      );
      await db.upsertContact(
        makeContact(
          localId: '3',
          firstName: 'Deleted',
          lastName: 'User',
          isDeleted: true,
        ),
      );

      final contacts = await db.watchContacts().first;
      expect(contacts.map((c) => c.localId), ['1', '2']);
      expect(await db.countVisibleContacts(), 2);
    });

    test('watchSearchContacts matches first, last, full name, and email', () async {
      await db.upsertContact(
        makeContact(
          localId: '1',
          firstName: 'Emily',
          lastName: 'Johnson',
          email: 'emily.j@example.com',
        ),
      );
      await db.upsertContact(
        makeContact(
          localId: '2',
          firstName: 'Michael',
          lastName: 'Williams',
          email: 'mike@company.org',
        ),
      );

      expect(
        (await db.watchSearchContacts('emily john').first).map((c) => c.localId),
        ['1'],
      );
      expect(
        (await db.watchSearchContacts('COMPANY.ORG').first)
            .map((c) => c.localId),
        ['2'],
      );
      expect(
        (await db.watchSearchContacts('   ').first).map((c) => c.localId),
        ['1', '2'],
      );
    });

    test('upsertContactsFromApi preserves pending/failed edits and deleted rows',
        () async {
      await db.upsertContact(
        makeContact(
          localId: 'local_10',
          serverId: 10,
          firstName: 'SyncedOld',
          syncStatus: SyncStatus.synced,
        ),
      );
      await db.upsertContact(
        makeContact(
          localId: 'local_11',
          serverId: 11,
          firstName: 'EditedOffline',
          syncStatus: SyncStatus.pending,
        ),
      );
      await db.upsertContact(
        makeContact(
          localId: 'local_12',
          serverId: 12,
          firstName: 'FailedEdit',
          syncStatus: SyncStatus.failed,
        ),
      );
      await db.upsertContact(
        makeContact(
          localId: 'local_13',
          serverId: 13,
          firstName: 'DeletedOffline',
          syncStatus: SyncStatus.pending,
          isDeleted: true,
        ),
      );

      await db.upsertContactsFromApi([
        makeContact(localId: 'srv_10', serverId: 10, firstName: 'SyncedNew'),
        makeContact(localId: 'srv_11', serverId: 11, firstName: 'ServerName11'),
        makeContact(localId: 'srv_12', serverId: 12, firstName: 'ServerName12'),
        makeContact(localId: 'srv_13', serverId: 13, firstName: 'ServerName13'),
      ]);

      final c10 = await db.getContactByLocalId('local_10');
      final c11 = await db.getContactByLocalId('local_11');
      final c12 = await db.getContactByLocalId('local_12');
      final c13 = await db.getContactByLocalId('local_13');

      expect(c10?.firstName, 'SyncedNew');
      expect(c11?.firstName, 'EditedOffline');
      expect(c12?.firstName, 'FailedEdit');
      expect(c13?.isDeleted, isTrue);
    });
  });

  group('PendingOperationsTable queue', () {
    test('enqueues, updates failure metadata, and removes operations', () async {
      final id = await db.enqueueOperation(
        contactLocalId: 'local_1',
        operationType: OperationType.create,
        payloadJson: '{"firstName":"Ada"}',
        createdAt: DateTime.utc(2026, 1, 1),
      );

      var ops = await db.watchPendingOperations().first;
      expect(ops, hasLength(1));
      expect(ops.first.id, id);
      expect(ops.first.operationType, OperationType.create);
      expect(ops.first.retryCount, 0);

      final retryAt = DateTime.utc(2026, 1, 1, 0, 1);
      await db.markOperationFailed(
        id,
        retryCount: 1,
        error: 'Timeout',
        nextRetryAt: retryAt,
      );

      ops = await db.getPendingOperations();
      expect(ops.first.retryCount, 1);
      expect(ops.first.lastError, 'Timeout');
      expect(ops.first.nextRetryAt, retryAt);

      await db.removeOperation(id);
      expect(await db.getPendingOperations(), isEmpty);
    });
  });
}
