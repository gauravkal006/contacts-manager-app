import 'package:contacts_manager_app/app/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_status.dart';
import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/pages/contact_detail_page.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

void main() {
  late MockContactsRepository mockRepo;

  setUp(() {
    mockRepo = MockContactsRepository();
  });

  Widget buildDetailApp(String localId) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Contacts')),
          routes: [
            GoRoute(
              path: 'detail/:id',
              builder: (_, state) => ContactDetailPage(
                localId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    )..push('/detail/$localId');

    return ProviderScope(
      overrides: [
        contactsRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
  }

  group('ContactDetailPage', () {
    testWidgets('shows full details, missing field fallbacks, and sync badge',
        (tester) async {
      final contact = Contact(
        localId: 'c1',
        firstName: 'Bartholomew-Longname-With-Symbols-@#',
        lastName: 'User',
        email: 'bart@example.com',
        phone: '',
        syncStatus: SyncStatus.pending,
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      when(() => mockRepo.watchContactById('c1'))
          .thenAnswer((_) => Stream.value(contact));

      await tester.pumpWidget(buildDetailApp('c1'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('bart@example.com'), findsOneWidget);
      expect(find.text('Not provided'), findsNWidgets(3));
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('shows Contact not found when contact does not exist',
        (tester) async {
      when(() => mockRepo.watchContactById('missing'))
          .thenAnswer((_) => Stream.value(null));

      await tester.pumpWidget(buildDetailApp('missing'));
      await tester.pumpAndSettle();

      expect(find.text('Contact not found'), findsOneWidget);
      expect(find.text('Back to Contacts'), findsOneWidget);
    });

    testWidgets('delete confirmation dialog cancels or deletes optimistically',
        (tester) async {
      final contact = Contact(
        localId: 'c2',
        serverId: 2,
        firstName: 'Emily',
        lastName: 'Johnson',
        email: 'emily@example.com',
        phone: '555-0100',
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      when(() => mockRepo.watchContactById('c2'))
          .thenAnswer((_) => Stream.value(contact));
      when(() => mockRepo.deleteContact('c2')).thenAnswer((_) async {});

      await tester.pumpWidget(buildDetailApp('c2'));
      await tester.pumpAndSettle();

      // Open dialog and tap Cancel.
      await tester.tap(find.byTooltip('Delete contact'));
      await tester.pumpAndSettle();
      expect(find.text('Delete contact?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => mockRepo.deleteContact(any()));

      // Open dialog and tap Delete.
      await tester.tap(find.byTooltip('Delete contact'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      verify(() => mockRepo.deleteContact('c2')).called(1);
    });

    testWidgets('handles landscape rotation and large text without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(640, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final contact = Contact(
        localId: 'c3',
        firstName: 'Long-Landscape-Name',
        lastName: 'With-Many-Characters',
        email: 'landscape.user@example.com',
        phone: '+1 555-0199',
        company: 'Very Long Company Name Incorporated',
        jobTitle: 'Senior Principal Systems Architect',
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      when(() => mockRepo.watchContactById('c3'))
          .thenAnswer((_) => Stream.value(contact));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
          child: buildDetailApp('c3'),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
