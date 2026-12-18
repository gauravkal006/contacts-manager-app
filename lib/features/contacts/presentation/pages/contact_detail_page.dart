import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../domain/entities/contact.dart';
import '../providers/contacts_list_controller.dart';
import '../providers/contacts_providers.dart';
import '../widgets/contact_avatar.dart';
import '../widgets/sync_status_badge.dart';

/// Displays full contact details from the local Drift database.
class ContactDetailPage extends ConsumerWidget {
  const ContactDetailPage({
    super.key,
    required this.localId,
  });

  final String localId;

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    Contact contact,
  ) async {
    final displayName =
        contact.fullName.isEmpty ? 'this contact' : contact.fullName;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete contact?'),
        content: Text(
          'Are you sure you want to delete $displayName?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(contactsRepositoryProvider).deleteContact(contact.localId);
    if (context.mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.contacts);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactAsync = ref.watch(contactByIdStreamProvider(localId));

    return contactAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Contact Detail')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Contact Detail')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error loading contact: $error'),
          ),
        ),
      ),
      data: (contact) {
        if (contact == null) {
          return _MissingContactView(
            onBack: () => context.go(AppRoutes.contacts),
          );
        }

        final theme = Theme.of(context);
        final displayName =
            contact.fullName.isEmpty ? 'Unnamed Contact' : contact.fullName;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Contact Detail'),
            actions: [
              IconButton(
                tooltip: 'Edit contact',
                onPressed: () =>
                    context.push(AppRoutes.editPath(contact.localId)),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete contact',
                onPressed: () => _confirmAndDelete(context, ref, contact),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          ContactAvatar(
                            initials: contact.initials,
                            imageUrl: contact.imageUrl,
                            radius: 40,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            displayName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          SyncStatusBadge(status: contact.syncStatus),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        _DetailFieldTile(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: _orFallback(contact.email, 'Not provided'),
                        ),
                        const Divider(height: 1),
                        _DetailFieldTile(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: _orFallback(contact.phone, 'Not provided'),
                        ),
                        const Divider(height: 1),
                        _DetailFieldTile(
                          icon: Icons.business_outlined,
                          label: 'Company',
                          value: _orFallback(contact.company, 'Not provided'),
                        ),
                        const Divider(height: 1),
                        _DetailFieldTile(
                          icon: Icons.work_outline,
                          label: 'Job Title',
                          value: _orFallback(contact.jobTitle, 'Not provided'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _orFallback(String? value, String fallback) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return fallback;
    return trimmed;
  }
}

class _DetailFieldTile extends StatelessWidget {
  const _DetailFieldTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value,
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}

class _MissingContactView extends StatelessWidget {
  const _MissingContactView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Detail')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_off_outlined,
                size: 56,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                'Contact not found',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'This contact may have been deleted.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onBack,
                child: const Text('Back to Contacts'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
