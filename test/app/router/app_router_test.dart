import 'package:contacts_manager_app/app/router/app_router.dart';
import 'package:contacts_manager_app/app/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/pending_operation.dart';
import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

void main() {
  group('AppRoutes helpers', () {
    test('detailPath and editPath format IDs correctly', () {
      expect(AppRoutes.detailPath('abc-123'), '/contacts/abc-123');
      expect(AppRoutes.editPath('abc-123'), '/contacts/abc-123/edit');
    });
  });

  group('createAppRouter', () {
    testWidgets('navigates to detail and edit routes', (tester) async {
      final mockRepo = MockContactsRepository();
      final sample = Contact(
        localId: '42',
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        phone: '555-0142',
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      when(() => mockRepo.watchContactById('42'))
          .thenAnswer((_) => Stream.value(sample));

      final router = createAppRouter(initialLocation: AppRoutes.detailPath('42'));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            contactsRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Contact Detail'), findsOneWidget);
      expect(find.text('Ada Lovelace'), findsOneWidget);

      router.go(AppRoutes.editPath('42'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Contact'), findsOneWidget);
      expect(find.text('Ada'), findsOneWidget);
    });

    testWidgets('shows fallback page for unknown route and returns home', (
      tester,
    ) async {
      final mockRepo = MockContactsRepository();
      when(() => mockRepo.watchContacts())
          .thenAnswer((_) => Stream.value(const <Contact>[]));
      when(() => mockRepo.watchPendingOperations())
          .thenAnswer((_) => Stream.value(const <PendingOperation>[]));
      when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
          .thenAnswer((_) async => 0);

      final router = createAppRouter(initialLocation: '/unknown-route');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            contactsRepositoryProvider.overrideWithValue(mockRepo),
            isSyncingStreamProvider.overrideWith((_) => Stream.value(false)),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Page Not Found'), findsOneWidget);
      expect(find.text('Back to Contacts'), findsOneWidget);

      await tester.tap(find.text('Back to Contacts'));
      await tester.pumpAndSettle();

      expect(find.text('Contacts'), findsOneWidget);
    });
  });
}
