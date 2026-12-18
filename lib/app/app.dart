import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/contacts/presentation/providers/contacts_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget configuring Riverpod, Material 3 theming, and GoRouter.
class ContactsManagerApp extends ConsumerWidget {
  const ContactsManagerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ensure SyncEngine starts on app launch and listens for reconnects.
    ref.watch(syncEngineProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Contacts Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
