import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../domain/entities/contact.dart';
import '../providers/contacts_list_controller.dart';
import '../widgets/contact_list_tile.dart';

/// Main contacts list screen backed strictly by the local Drift watch stream.
class ContactsListPage extends ConsumerStatefulWidget {
  const ContactsListPage({super.key});

  @override
  ConsumerState<ContactsListPage> createState() => _ContactsListPageState();
}

class _ContactsListPageState extends ConsumerState<ContactsListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future.microtask(
      () => ref.read(contactsListControllerProvider.notifier).ensureInitialized(),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(contactsListControllerProvider.notifier).loadNextPage();
    }
  }

  Future<void> _onRefresh() async {
    final error =
        await ref.read(contactsListControllerProvider.notifier).refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactsStreamProvider);
    final pagination = ref.watch(contactsListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
      ),
      body: contactsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorStateView(
          icon: Icons.storage_outlined,
          title: 'Failed to load local contacts',
          message: error.toString(),
          onRetry: () => ref.invalidate(contactsStreamProvider),
        ),
        data: (contacts) => _buildContent(context, contacts, pagination),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.contactNew),
        tooltip: 'Add contact',
        child: const Icon(Icons.person_add_alt_1),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Contact> contacts,
    ContactsPaginationState pagination,
  ) {
    if (contacts.isEmpty) {
      if (pagination.isInitialLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (pagination.initialError != null) {
        return _ErrorStateView(
          icon: pagination.isOfflineError
              ? Icons.wifi_off_rounded
              : Icons.error_outline,
          title: pagination.isOfflineError
              ? 'You are offline'
              : 'Could not load contacts',
          message: pagination.initialError!,
          onRetry: () =>
              ref.read(contactsListControllerProvider.notifier).loadInitial(),
        );
      }
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 140),
            _EmptyContactsView(),
          ],
        ),
      );
    }

    final showFooter =
        pagination.isLoadingMore || pagination.paginationError != null;
    final itemCount = contacts.length + (showFooter ? 1 : 0);

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: itemCount,
        separatorBuilder: (_, index) {
          if (index >= contacts.length - 1) {
            return const SizedBox.shrink();
          }
          return const Divider(height: 1, indent: 76);
        },
        itemBuilder: (context, index) {
          if (index >= contacts.length) {
            return _PaginationFooter(
              isLoading: pagination.isLoadingMore,
              error: pagination.paginationError,
              onRetry: () => ref
                  .read(contactsListControllerProvider.notifier)
                  .loadNextPage(),
            );
          }

          final contact = contacts[index];
          return ContactListTile(
            contact: contact,
            onTap: () => context.push(AppRoutes.detailPath(contact.localId)),
          );
        },
      ),
    );
  }
}

class _EmptyContactsView extends StatelessWidget {
  const _EmptyContactsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.contacts_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No contacts yet',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Pull down to refresh or tap + to add your first contact.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    required this.icon,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
