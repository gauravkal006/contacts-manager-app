import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
        builder: (context, state) => const _RoutePlaceholderPage(
          title: 'New Contact',
          subtitle: 'Create contact form will be implemented in Module 6.',
        ),
      ),
      GoRoute(
        path: AppRoutes.contactDetail,
        name: 'contact-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _RoutePlaceholderPage(
            title: 'Contact Detail',
            subtitle: 'Contact ID: $id (Module 6)',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.contactEdit,
        name: 'contact-edit',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _RoutePlaceholderPage(
            title: 'Edit Contact',
            subtitle: 'Editing contact ID: $id (Module 6)',
          );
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

class _RoutePlaceholderPage extends StatelessWidget {
  const _RoutePlaceholderPage({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}
