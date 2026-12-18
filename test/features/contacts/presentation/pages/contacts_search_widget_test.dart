import 'dart:async';

import 'package:contacts_manager_app/app/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/pending_operation.dart';
import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/pages/contacts_list_page.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

Contact _contact(String id, String firstName, String lastName) {
  return Contact(
    localId: id,
    firstName: firstName,
    lastName: lastName,
    email: '${firstName.toLowerCase()}@example.com',
    phone: '555-0100',
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late MockContactsRepository mockRepo;

  setUp(() {
    mockRepo = MockContactsRepository();
    when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
        .thenAnswer((_) async => 40);
    when(() => mockRepo.watchPendingOperations())
        .thenAnswer((_) => Stream.value(const <PendingOperation>[]));
    when(
      () => mockRepo.searchRemoteAndCache(
        any(),
        isStale: any(named: 'isStale'),
      ),
    ).thenAnswer((_) async {});
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        contactsRepositoryProvider.overrideWithValue(mockRepo),
        isSyncingStreamProvider.overrideWith((_) => Stream.value(false)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const ContactsListPage(),
      ),
    );
  }

  group('ContactsListPage search', () {
    testWidgets(
        'filters via local DB after 350 ms debounce and clears empty search',
        (tester) async {
      final allContacts = List.generate(
        20,
        (i) => _contact('c_$i', i == 0 ? 'Emily' : 'User$i', 'Test'),
      );

      when(() => mockRepo.watchContacts())
          .thenAnswer((_) => Stream.value(allContacts));
      when(() => mockRepo.watchSearchContacts('Emily'))
          .thenAnswer((_) => Stream.value([allContacts.first]));
      when(() => mockRepo.watchSearchContacts('NoMatch'))
          .thenAnswer((_) => Stream.value(const <Contact>[]));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Emily Test'), findsOneWidget);

      // Type a non-matching query and wait past 350 ms debounce.
      await tester.enterText(find.byType(TextField), 'NoMatch');
      await tester.pump(const Duration(milliseconds: 360));
      await tester.pumpAndSettle();

      expect(find.text('No matching contacts'), findsOneWidget);
      expect(find.text('Clear search'), findsOneWidget);

      // Tap Clear search and verify full list returns.
      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();

      expect(find.text('Emily Test'), findsOneWidget);
      expect(find.text('User1 Test'), findsOneWidget);
    });

    testWidgets('searching does not trigger infinite scroll pagination',
        (tester) async {
      final searchMatches = List.generate(
        20,
        (i) => _contact('s_$i', 'Match$i', 'User'),
      );
      when(() => mockRepo.watchContacts())
          .thenAnswer((_) => Stream.value(searchMatches));
      when(() => mockRepo.watchSearchContacts('Match'))
          .thenAnswer((_) => Stream.value(searchMatches));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Match');
      await tester.pump(const Duration(milliseconds: 360));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();

      verifyNever(() => mockRepo.fetchNextPage(limit: 20, skip: 20));
    });
  });
}
