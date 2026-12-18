import 'dart:async';

import 'package:contacts_manager_app/app/theme/app_theme.dart';
import 'package:contacts_manager_app/core/error/app_failure.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_status.dart';
import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/pages/contacts_list_page.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

Contact _contact({
  required String id,
  String firstName = 'Alice',
  String lastName = 'Smith',
  String email = 'alice@example.com',
  String phone = '555-0100',
  SyncStatus syncStatus = SyncStatus.synced,
}) {
  return Contact(
    localId: id,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phone: phone,
    syncStatus: syncStatus,
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late MockContactsRepository mockRepo;
  late StreamController<List<Contact>> contactsController;

  setUp(() {
    mockRepo = MockContactsRepository();
    contactsController = StreamController<List<Contact>>.broadcast();
    when(() => mockRepo.watchContacts())
        .thenAnswer((_) => contactsController.stream);
  });

  tearDown(() async {
    await contactsController.close();
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        contactsRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const ContactsListPage(),
      ),
    );
  }

  group('ContactsListPage', () {
    testWidgets('shows initial loading spinner while fetching first page',
        (tester) async {
      final completer = Completer<int>();
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
          .thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildSubject());
      contactsController.add(const []);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(0);
      await tester.pumpAndSettle();
      expect(find.text('No contacts yet'), findsOneWidget);
    });

    testWidgets(
        'first launch offline shows offline state with retry and recovers on tap',
        (tester) async {
      var shouldFail = true;
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 0)).thenAnswer((_) async {
        if (shouldFail) {
          throw const NetworkFailure();
        }
        contactsController.add([_contact(id: '1', firstName: 'Recovered')]);
        return 1;
      });

      await tester.pumpWidget(buildSubject());
      contactsController.add(const []);
      await tester.pumpAndSettle();

      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Recovered Smith'), findsOneWidget);
    });

    testWidgets(
        'renders long names without overflow, missing field fallbacks, and sync badges',
        (tester) async {
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
          .thenAnswer((_) async => 3);

      await tester.pumpWidget(buildSubject());
      contactsController.add([
        _contact(
          id: '1',
          firstName: 'Bartholomew-Alexandrian-Maximilian',
          lastName: 'Von-Schwarzenegger-III',
          email: '',
          phone: '',
          syncStatus: SyncStatus.synced,
        ),
        _contact(
          id: '2',
          firstName: 'Pending',
          lastName: 'User',
          syncStatus: SyncStatus.pending,
        ),
        _contact(
          id: '3',
          firstName: 'Failed',
          lastName: 'User',
          syncStatus: SyncStatus.failed,
        ),
      ]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('No email'), findsOneWidget);
      expect(find.text('No phone'), findsOneWidget);
      expect(find.text('Synced'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets(
        'failed next page keeps loaded contacts and shows Retry in footer',
        (tester) async {
      final page1 = List.generate(
        20,
        (i) => _contact(id: 'c_$i', firstName: 'User$i', lastName: 'Test'),
      );
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
          .thenAnswer((_) async => 40);
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 20))
          .thenThrow(const ServerFailure('Page 2 failed', statusCode: 500));

      await tester.pumpWidget(buildSubject());
      contactsController.add(page1);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();

      expect(find.text('User19 Test'), findsOneWidget);
      expect(find.text('Page 2 failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('pull to refresh triggers refreshContacts', (tester) async {
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
          .thenAnswer((_) async => 1);
      when(() => mockRepo.refreshContacts(limit: 20))
          .thenAnswer((_) async => 1);

      await tester.pumpWidget(buildSubject());
      contactsController.add([_contact(id: '1', firstName: 'Emily')]);
      await tester.pumpAndSettle();

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      verify(() => mockRepo.refreshContacts(limit: 20)).called(1);
    });
  });
}
