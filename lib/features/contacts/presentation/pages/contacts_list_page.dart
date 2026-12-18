import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_router.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/pending_operation.dart';
import '../providers/contacts_list_controller.dart';
import '../providers/contacts_providers.dart';
import '../providers/contacts_search_controller.dart';
import '../widgets/contact_list_tile.dart';

/// Main contacts list screen backed strictly by the local Drift watch stream.
class ContactsListPage extends ConsumerStatefulWidget {
  const ContactsListPage({super.key});

  @override
  ConsumerState<ContactsListPage> createState() => _ContactsListPageState();
}

class _ContactsListPageState extends ConsumerState<ContactsListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (ref.read(contactsSearchControllerProvider).isSearching) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(contactsListControllerProvider.notifier).loadNextPage();
    }
  }

  Future<void> _onRefresh() async {
    final searchState = ref.read(contactsSearchControllerProvider);
    if (searchState.isSearching) {
      await ref
          .read(contactsSearchControllerProvider.notifier)
          .refreshCurrentSearch();
      return;
    }

    final error =
        await ref.read(contactsListControllerProvider.notifier).refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(contactsSearchControllerProvider.notifier).clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(visibleContactsStreamProvider);
    final pagination = ref.watch(contactsListControllerProvider);
    final searchState = ref.watch(contactsSearchControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => ref
                  .read(contactsSearchControllerProvider.notifier)
                  .onQueryChanged(value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchState.rawQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close),
                      )
                    : null,
              ),
            ),
          ),
          if (searchState.isSearchingRemote)
            const LinearProgressIndicator(minHeight: 2),
          const _SyncStatusBanner(),
          Expanded(
            child: contactsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _ErrorStateView(
                icon: Icons.storage_outlined,
                title: 'Failed to load local contacts',
                message: error.toString(),
                onRetry: () => ref.invalidate(visibleContactsStreamProvider),
              ),
              data: (contacts) =>
                  _buildContent(context, contacts, pagination, searchState),
            ),
          ),
        ],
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
    ContactsSearchState searchState,
  ) {
    if (contacts.isEmpty) {
      if (searchState.isSearching) {
        return _EmptySearchView(
          query: searchState.debouncedQuery,
          onClear: _clearSearch,
        );
      }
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
            SizedBox(height: 120),
            _EmptyContactsView(),
          ],
        ),
      );
    }

    final showFooter = !searchState.isSearching &&
        (pagination.isLoadingMore || pagination.paginationError != null);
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

class _EmptySearchView extends StatelessWidget {
  const _EmptySearchView({
    required this.query,
    required this.onClear,
  });

  final String query;
  final VoidCallback onClear;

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
              Icons.search_off_rounded,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No matching contacts',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'No contacts found for "$query".',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onClear,
              icon: const Icon(Icons.close),
              label: const Text('Clear search'),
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

class _SyncStatusBanner extends ConsumerWidget {
  const _SyncStatusBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSyncing = ref.watch(isSyncingStreamProvider).value ?? false;
    final ops = ref.watch(pendingOperationsStreamProvider).value ??
        const <PendingOperation>[];

    final failedCount = ops.where((op) => op.retryCount >= 3).length;
    final pendingCount = ops.length - failedCount;

    if (!isSyncing && pendingCount == 0 && failedCount == 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasFailures = failedCount > 0 && !isSyncing;

    final String label;
    if (isSyncing) {
      label = ops.isEmpty ? 'Syncing...' : 'Syncing (${ops.length})...';
    } else if (failedCount > 0 && pendingCount > 0) {
      label = '$failedCount failed, $pendingCount pending';
    } else if (failedCount > 0) {
      label = '$failedCount failed';
    } else {
      label = '$pendingCount pending';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: hasFailures
          ? colorScheme.errorContainer
          : colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          if (isSyncing)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              hasFailures ? Icons.error_outline : Icons.schedule,
              size: 18,
              color: hasFailures
                  ? colorScheme.onErrorContainer
                  : colorScheme.primary,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: hasFailures
                    ? colorScheme.onErrorContainer
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (!isSyncing && failedCount > 0)
            TextButton(
              onPressed: () => ref.read(retryFailedSyncActionProvider)(),
              child: const Text('Retry'),
            )
          else if (!isSyncing && pendingCount > 0)
            TextButton(
              onPressed: () => ref.read(syncNowActionProvider)(),
              child: const Text('Sync now'),
            ),
        ],
      ),
    );
  }
}
