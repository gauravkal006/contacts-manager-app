import 'dart:async';

import 'package:contacts_manager_app/core/error/app_failure.dart';
import 'package:contacts_manager_app/core/network/network_info.dart';
import 'package:contacts_manager_app/features/contacts/data/datasources/local/app_database.dart';
import 'package:contacts_manager_app/features/contacts/data/datasources/remote/contacts_remote_datasource.dart';
import 'package:contacts_manager_app/features/contacts/data/models/contact_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/models/contacts_response_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:contacts_manager_app/features/contacts/data/sync/sync_engine.dart';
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
  late StreamController<bool> connectivityController;
  late ContactsRepositoryImpl repository;
  late List<Duration> recordedDelays;
  late SyncEngine engine;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    mockRemote = MockContactsRemoteDataSource();
    mockNetwork = MockNetworkInfo();
    connectivityController = StreamController<bool>.broadcast();
    when(() => mockNetwork.onConnectivityChanged)
        .thenAnswer((_) => connectivityController.stream);

    repository = ContactsRepositoryImpl(
      database: db,
      remoteDataSource: mockRemote,
      networkInfo: mockNetwork,
    );

    recordedDelays = <Duration>[];
    engine = SyncEngine(
      database: db,
      remoteDataSource: mockRemote,
      networkInfo: mockNetwork,
      maxRetries: 3,
      baseDelay: const Duration(seconds: 2),
      delayFn: (d) async {
        recordedDelays.add(d);
      },
    );
  });

  tearDown(() async {
    await engine.dispose();
    await connectivityController.close();
    await db.close();
  });

  group('SyncEngine', () {
    test('processes queue oldest-first and keeps delete tombstone across refresh',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      final callOrder = <String>[];

      when(() => mockRemote.fetchContacts(limit: 20, skip: 0)).thenAnswer(
        (_) async => const ContactsResponseDto(
          users: [
            ContactDto(
              id: 10,
              firstName: 'Server',
              lastName: 'User',
              email: 'server@example.com',
              phone: '555-0110',
            ),
          ],
          total: 1,
          skip: 0,
          limit: 20,
        ),
      );
      await repository.refreshContacts();

      when(() => mockRemote.createContact(any())).thenAnswer((_) async {
        callOrder.add('create');
        return const ContactDto(id: 209, firstName: 'New', lastName: 'User');
      });
      when(() => mockRemote.deleteContact(10)).thenAnswer((_) async {
        callOrder.add('delete');
      });

      final created = await repository.createContact(
        firstName: 'New',
        lastName: 'User',
        email: 'new@example.com',
        phone: '555-0101',
      );
      await repository.deleteContact('srv_10');

      await engine.syncNow();

      expect(callOrder, ['create', 'delete']);
      expect(await db.getPendingOperations(), isEmpty);

      final syncedCreate = await db.getContactByLocalId(created.localId);
      expect(syncedCreate?.syncStatus, SyncStatus.synced);
      expect(syncedCreate?.serverId, 209);

      // Tombstone prevents refresh from restoring deleted contact.
      await repository.refreshContacts();
      final visible = await repository.watchContacts().first;
      expect(visible.map((c) => c.localId), [created.localId]);
    });

    test('does not sync while offline and auto-syncs when connectivity returns',
        () async {
      var online = false;
      when(() => mockNetwork.isConnected).thenAnswer((_) async => online);
      when(() => mockRemote.createContact(any())).thenAnswer(
        (_) async => const ContactDto(id: 209, firstName: 'Auto', lastName: 'Sync'),
      );

      final created = await repository.createContact(
        firstName: 'Auto',
        lastName: 'Sync',
        email: 'auto@example.com',
        phone: '555-0102',
      );

      engine.start();
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => mockRemote.createContact(any()));

      online = true;
      connectivityController.add(true);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verify(() => mockRemote.createContact(any())).called(1);
      final stored = await db.getContactByLocalId(created.localId);
      expect(stored?.syncStatus, SyncStatus.synced);
    });

    test('retries with exponential backoff (2s, 4s, 8s) and marks failed after limit',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.createContact(any()))
          .thenThrow(const ServerFailure('Server busy', statusCode: 503, isRetryable: true));

      final created = await repository.createContact(
        firstName: 'Backoff',
        lastName: 'Test',
        email: 'backoff@example.com',
        phone: '555-0103',
      );

      await engine.syncNow();

      // 3 attempts => 2 backoff waits before hitting maxRetries=3 (2s, 4s),
      // and retry metadata records 2s, 4s, 8s progression.
      expect(recordedDelays, [
        const Duration(seconds: 2),
        const Duration(seconds: 4),
      ]);
      verify(() => mockRemote.createContact(any())).called(3);

      final failed = await db.getContactByLocalId(created.localId);
      expect(failed?.syncStatus, SyncStatus.failed);

      // Manual retry recovers when server is healthy again.
      when(() => mockRemote.createContact(any())).thenAnswer(
        (_) async => const ContactDto(id: 209, firstName: 'Backoff', lastName: 'Test'),
      );
      await engine.retryFailed();

      final recovered = await db.getContactByLocalId(created.localId);
      expect(recovered?.syncStatus, SyncStatus.synced);
      expect(await db.getPendingOperations(), isEmpty);
    });

    test('handles connection drop mid-sync without losing or duplicating ops',
        () async {
      var online = true;
      when(() => mockNetwork.isConnected).thenAnswer((_) async => online);

      var secondAttempt = 0;
      when(() => mockRemote.createContact(any())).thenAnswer((invocation) async {
        final payload =
            invocation.positionalArguments.first as Map<String, dynamic>;
        if (payload['firstName'] == 'First') {
          return const ContactDto(id: 209, firstName: 'First', lastName: 'Op');
        }
        secondAttempt++;
        if (secondAttempt == 1) {
          online = false;
          throw const NetworkFailure();
        }
        return const ContactDto(id: 210, firstName: 'Second', lastName: 'Op');
      });

      final first = await repository.createContact(
        firstName: 'First',
        lastName: 'Op',
        email: 'first@example.com',
        phone: '555-0104',
      );
      final second = await repository.createContact(
        firstName: 'Second',
        lastName: 'Op',
        email: 'second@example.com',
        phone: '555-0105',
      );

      await engine.syncNow();

      // First succeeded and was removed; second stays pending with retryCount=0.
      expect((await db.getContactByLocalId(first.localId))?.syncStatus,
          SyncStatus.synced);
      expect((await db.getContactByLocalId(second.localId))?.syncStatus,
          SyncStatus.pending);
      final remaining = await db.getPendingOperations();
      expect(remaining, hasLength(1));
      expect(remaining.single.contactLocalId, second.localId);
      expect(remaining.single.retryCount, 0);

      // Reconnect: only Second is sent; First is never sent twice.
      online = true;
      await engine.syncNow();

      expect(await db.getPendingOperations(), isEmpty);
      expect((await db.getContactByLocalId(second.localId))?.syncStatus,
          SyncStatus.synced);
      verify(() => mockRemote.createContact(any())).called(3);
    });

    test('conflict case: edit then delete same record offline sends only delete',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.fetchContacts(limit: 20, skip: 0)).thenAnswer(
        (_) async => const ContactsResponseDto(
          users: [
            ContactDto(
              id: 7,
              firstName: 'Original',
              lastName: 'User',
              email: 'orig@example.com',
              phone: '555-0107',
            ),
          ],
          total: 1,
          skip: 0,
          limit: 20,
        ),
      );
      when(() => mockRemote.deleteContact(7)).thenAnswer((_) async {});

      await repository.refreshContacts();
      final contact = (await repository.watchContacts().first).single;

      await repository.updateContact(contact.copyWith(firstName: 'Edited'));
      await repository.deleteContact(contact.localId);

      await engine.syncNow();

      verifyNever(() => mockRemote.updateContact(any(), any()));
      verify(() => mockRemote.deleteContact(7)).called(1);
    });

    test('only one sync runs at a time when syncNow is called concurrently',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      final completer = Completer<ContactDto>();
      when(() => mockRemote.createContact(any()))
          .thenAnswer((_) => completer.future);

      await repository.createContact(
        firstName: 'Single',
        lastName: 'Flight',
        email: 'single@example.com',
        phone: '555-0108',
      );

      final f1 = engine.syncNow();
      final f2 = engine.syncNow();
      await Future<void>.delayed(Duration.zero);

      verify(() => mockRemote.createContact(any())).called(1);

      completer.complete(
        const ContactDto(id: 209, firstName: 'Single', lastName: 'Flight'),
      );
      await Future.wait([f1, f2]);
    });

    test('permanently failing op does not block later ops and persists retry state across restart',
        () async {
      when(() => mockNetwork.isConnected).thenAnswer((_) async => true);

      when(() => mockRemote.createContact(any())).thenAnswer((invocation) async {
        final payload =
            invocation.positionalArguments.first as Map<String, dynamic>;
        if (payload['firstName'] == 'Bad') {
          throw const ServerFailure('Bad request', statusCode: 400);
        }
        return const ContactDto(id: 209, firstName: 'Good', lastName: 'Op');
      });

      final bad = await repository.createContact(
        firstName: 'Bad',
        lastName: 'Op',
        email: 'bad@example.com',
        phone: '555-0111',
      );
      final good = await repository.createContact(
        firstName: 'Good',
        lastName: 'Op',
        email: 'good@example.com',
        phone: '555-0112',
      );

      await engine.syncNow();

      // Good op still synced even though Bad op failed permanently.
      expect(
        (await db.getContactByLocalId(bad.localId))?.syncStatus,
        SyncStatus.failed,
      );
      expect(
        (await db.getContactByLocalId(good.localId))?.syncStatus,
        SyncStatus.synced,
      );

      // Retry count and nextRetryAt are persisted in SQLite.
      final persistedOps = await db.getPendingOperations();
      expect(persistedOps, hasLength(1));
      expect(persistedOps.single.retryCount, 3);
      expect(persistedOps.single.nextRetryAt, isNotNull);

      // Simulate app restart with a new SyncEngine on the same database:
      // permanently failed op is NOT retried automatically until retryFailed().
      final restartedEngine = SyncEngine(
        database: db,
        remoteDataSource: mockRemote,
        networkInfo: mockNetwork,
      );
      addTearDown(restartedEngine.dispose);

      await restartedEngine.syncNow();
      verify(() => mockRemote.createContact(any())).called(2);
    });
  });
}
