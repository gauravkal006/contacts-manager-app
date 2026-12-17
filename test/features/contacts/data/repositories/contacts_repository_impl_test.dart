import 'package:contacts_manager_app/core/error/app_failure.dart';
import 'package:contacts_manager_app/core/network/network_info.dart';
import 'package:contacts_manager_app/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager_app/features/contacts/data/datasources/remote/contacts_remote_datasource.dart';
import 'package:contacts_manager_app/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/contacts_response_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/pending_operation.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_status.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRemoteDataSource extends Mock
    implements ContactsRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late AppDatabase db;
  late MockContactsRemoteDataSource mockRemote;
  late MockNetworkInfo mockNetwork;
  late ContactsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    mockRemote = MockContactsRemoteDataSource();
    mockNetwork = MockNetworkInfo();
    repository = ContactsRepositoryImpl(
      database: db,
      remoteDataSource: mockRemote,
      networkInfo: mockNetwork,
    );
  });

  tearDown(() async {
    await db.close();
  });

  ContactsResponseDto serverPage({
    int id = 1,
    String firstName = 'Emily',
    String lastName = 'Johnson',
  }) {
    return ContactsResponseDto(
      users: [
        ContactDto(
          id: id,
          firstName: firstName,
          lastName: lastName,
          email: '$firstName@example.com'.toLowerCase(),
          phone: '555-0100',
        ),
      ],
      total: 1,
      skip: 0,
      limit: 20,
    );
  }

  group('fetchNextPage & refreshContacts', () {
    test('throws NetworkFailure when offline without calling remote', () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => false);

      await expectLater(
        repository.fetchNextPage(limit: 20, skip: 0),
        throwsA(isA<NetworkFailure>()),
      );
      verifyNever(
        () => mockRemote.fetchContacts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
        ),
      );
    });

    test('refresh does NOT restore a deleted contact even after sync', () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.fetchContacts(limit: 20, skip: 0))
          .thenAnswer((_) async => serverPage(id: 1, firstName: 'Emily'));
      when(() => mockRemote.deleteContact(1)).thenAnswer((_) async {});

      await repository.refreshContacts();
      expect(await repository.watchContacts().first, hasLength(1));

      await repository.deleteContact('srv_1');
      await repository.syncPendingOperations();

      // Queue is now empty and contact is marked synced, but tombstone remains.
      expect(await db.getPendingOperations(), isEmpty);
      expect(await repository.watchContacts().first, isEmpty);

      // DummyJSON still returns id=1 on next refresh; it must NOT reappear.
      await repository.refreshContacts();
      expect(await repository.watchContacts().first, isEmpty);
    });

    test('refresh does NOT overwrite a local edit even after sync', () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.fetchContacts(limit: 20, skip: 0))
          .thenAnswer((_) async => serverPage(id: 1, firstName: 'Emily'));
      when(() => mockRemote.updateContact(1, any())).thenAnswer(
        (_) async => const ContactDto(
          id: 1,
          firstName: 'Emily-Edited',
          lastName: 'Johnson',
        ),
      );

      await repository.refreshContacts();
      final original = (await repository.watchContacts().first).single;

      await repository.updateContact(original.copyWith(firstName: 'Emily-Edited'));
      await repository.syncPendingOperations();

      // DummyJSON still returns old 'Emily' on next refresh; local edit must win.
      await repository.refreshContacts();
      final afterRefresh = (await repository.watchContacts().first).single;
      expect(afterRefresh.firstName, 'Emily-Edited');
      expect(afterRefresh.syncStatus, SyncStatus.synced);
    });
  });

  group('offline create, edit, delete & sync', () {
    test('multiple creates keep distinct localIds when DummyJSON returns same serverId',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.createContact(any())).thenAnswer(
        (_) async => const ContactDto(
          id: 209,
          firstName: 'Stub',
          lastName: 'User',
        ),
      );

      final first = await repository.createContact(
        firstName: 'Alice',
        lastName: 'One',
        email: 'alice@example.com',
        phone: '111',
      );
      final second = await repository.createContact(
        firstName: 'Bob',
        lastName: 'Two',
        email: 'bob@example.com',
        phone: '222',
      );

      expect(first.localId, isNot(second.localId));

      await repository.syncPendingOperations();

      final contacts = await repository.watchContacts().first;
      expect(contacts, hasLength(2));
      expect(contacts.every((c) => c.serverId == 209), isTrue);
      expect(contacts.every((c) => c.syncStatus == SyncStatus.synced), isTrue);
      expect(contacts.map((c) => c.firstName), containsAll(['Alice', 'Bob']));
    });

    test('editing then deleting an offline-created contact removes it cleanly',
        () async {
      final created = await repository.createContact(
        firstName: 'Draft',
        lastName: 'User',
        email: 'draft@example.com',
        phone: '000',
      );

      await repository.updateContact(created.copyWith(firstName: 'Draft2'));
      var ops = await db.getPendingOperations();
      expect(ops, hasLength(1));
      expect(ops.single.operationType, OperationType.create);

      await repository.deleteContact(created.localId);
      expect(await db.getPendingOperations(), isEmpty);
      expect(await repository.watchContacts().first, isEmpty);
    });

    test('marks contact failed and records retry metadata when sync fails',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.createContact(any()))
          .thenThrow(const ServerFailure('Service down', statusCode: 503));

      final created = await repository.createContact(
        firstName: 'Retry',
        lastName: 'Case',
        email: 'retry@example.com',
        phone: '999',
      );

      await expectLater(
        repository.syncPendingOperations(),
        throwsA(isA<ServerFailure>()),
      );

      final stored = await db.getContactByLocalId(created.localId);
      expect(stored?.syncStatus, SyncStatus.failed);

      final ops = await db.getPendingOperations();
      expect(ops, hasLength(1));
      expect(ops.single.retryCount, 1);
      expect(ops.single.lastError, 'Service down');
      expect(ops.single.nextRetryAt, isNotNull);
    });
  });
}
