import 'package:contacts_manager_app/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ContactsManagerApp renders Material 3 shell and navigates to New Contact', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ContactsManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Offline-First Contacts Manager'), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.darkTheme?.useMaterial3, isTrue);

    await tester.tap(find.byTooltip('Add contact'));
    await tester.pumpAndSettle();

    expect(find.text('New Contact'), findsOneWidget);
  });
}
