import 'dart:async';

import 'package:contacts_manager_app/app/app.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager_app/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:contacts_manager_app/features/contacts/presentation/providers/contacts_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockContactsRepository extends Mock implements ContactsRepository {}

void main() {
  testWidgets(
      'ContactsManagerApp renders Material 3 shell and navigates to New Contact',
      (tester) async {
    final mockRepo = MockContactsRepository();
    when(() => mockRepo.watchContacts())
        .thenAnswer((_) => Stream.value(const <Contact>[]));
    when(() => mockRepo.fetchNextPage(limit: 20, skip: 0))
        .thenAnswer((_) async => 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contactsRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const ContactsManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('No contacts yet'), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.darkTheme?.useMaterial3, isTrue);

    await tester.tap(find.byTooltip('Add contact'));
    await tester.pumpAndSettle();

    expect(find.text('New Contact'), findsOneWidget);
  });
}
