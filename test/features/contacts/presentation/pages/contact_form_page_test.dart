import 'dart:async';

import 'package:contacts_manager_app/app/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/pages/contact_form_page.dart';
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

  Widget buildFormApp({String? localId}) {
    final router = GoRouter(
      initialLocation: '/form',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Home')),
        ),
        GoRoute(
          path: '/form',
          builder: (_, _) => ContactFormPage(localId: localId),
        ),
      ],
    );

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

  group('ContactFormPage', () {
    testWidgets('shows inline validation errors for missing name, invalid email, and invalid phone',
        (tester) async {
      await tester.pumpWidget(buildFormApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email *'),
        'not-an-email',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone *'),
        '123',
      );

      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('First name is required'), findsOneWidget);
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Enter a valid phone number'), findsOneWidget);

      verifyNever(
        () => mockRepo.createContact(
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
          email: any(named: 'email'),
          phone: any(named: 'phone'),
          company: any(named: 'company'),
          jobTitle: any(named: 'jobTitle'),
        ),
      );
    });

    testWidgets('blocks double-tap on Save while saving is in progress',
        (tester) async {
      final completer = Completer<Contact>();
      when(
        () => mockRepo.createContact(
          firstName: 'Ada',
          lastName: 'Lovelace',
          email: 'ada@example.com',
          phone: '+1 555-0100',
          company: null,
          jobTitle: null,
        ),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildFormApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'First name *'),
        'Ada',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Last name'),
        'Lovelace',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email *'),
        'ada@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone *'),
        '+1 555-0100',
      );

      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Saving...'), findsOneWidget);

      // Tap again while saving; should be ignored.
      await tester.tap(find.text('Saving...'), warnIfMissed: false);
      await tester.pump();

      verify(
        () => mockRepo.createContact(
          firstName: 'Ada',
          lastName: 'Lovelace',
          email: 'ada@example.com',
          phone: '+1 555-0100',
          company: null,
          jobTitle: null,
        ),
      ).called(1);

      completer.complete(
        Contact(
          localId: 'new-1',
          firstName: 'Ada',
          lastName: 'Lovelace',
          email: 'ada@example.com',
          phone: '+1 555-0100',
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('handles small screen and large text scale without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
          child: buildFormApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
