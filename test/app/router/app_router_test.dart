import 'package:contacts_manager_app/app/router/app_router.dart';
import 'package:contacts_manager_app/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRoutes helpers', () {
    test('detailPath and editPath format IDs correctly', () {
      expect(AppRoutes.detailPath('abc-123'), '/contacts/abc-123');
      expect(AppRoutes.editPath('abc-123'), '/contacts/abc-123/edit');
    });
  });

  group('createAppRouter', () {
    testWidgets('navigates to detail and edit routes', (tester) async {
      final router = createAppRouter(initialLocation: AppRoutes.detailPath('42'));

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Contact Detail'), findsOneWidget);
      expect(find.text('Contact ID: 42 (Module 6)'), findsOneWidget);

      router.go(AppRoutes.editPath('42'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Contact'), findsOneWidget);
      expect(find.text('Editing contact ID: 42 (Module 6)'), findsOneWidget);
    });

    testWidgets('shows fallback page for unknown route and returns home', (
      tester,
    ) async {
      final router = createAppRouter(initialLocation: '/unknown-route');

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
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
