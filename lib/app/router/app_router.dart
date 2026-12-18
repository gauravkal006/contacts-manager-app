import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/contacts/presentation/pages/contact_detail_page.dart';
import '../../features/contacts/presentation/pages/contact_form_page.dart';
import '../../features/contacts/presentation/pages/contacts_list_page.dart';

/// Named route paths used across the application.
abstract final class AppRoutes {
  static const contacts = '/';
  static const contactNew = '/contacts/new';
  static const contactDetail = '/contacts/:id';
  static const contactEdit = '/contacts/:id/edit';

  /// Returns the detail path for a given local contact [id].
  static String detailPath(String id) => '/contacts/$id';

  /// Returns the edit path for a given local contact [id].
  static String editPath(String id) => '/contacts/$id/edit';
}

/// Provides the configured [GoRouter] instance for the application.
final appRouterProvider = Provider<GoRouter>((ref) {
  return createAppRouter();
});

/// Builds a [GoRouter] instance (also usable directly in widget tests).
GoRouter createAppRouter({String initialLocation = AppRoutes.contacts}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.contacts,
        name: 'contacts',
        builder: (context, state) => const ContactsListPage(),
      ),
      GoRoute(
        path: AppRoutes.contactNew,
        name: 'contact-new',
        builder: (context, state) => const ContactFormPage(),
      ),
      GoRoute(
        path: AppRoutes.contactDetail,
        name: 'contact-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ContactDetailPage(localId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.contactEdit,
        name: 'contact-edit',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ContactFormPage(localId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                'Route not found: ${state.uri}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.contacts),
                child: const Text('Back to Contacts'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
