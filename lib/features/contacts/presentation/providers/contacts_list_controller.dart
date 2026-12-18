import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/contact.dart';
import 'contacts_providers.dart';

/// Watches all visible contacts from the local Drift database.
final contactsStreamProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsRepositoryProvider).watchContacts();
});

/// Watches a single visible contact by [localId] from the local Drift database.
final contactByIdStreamProvider =
    StreamProvider.family<Contact?, String>((ref, localId) {
  return ref.watch(contactsRepositoryProvider).watchContactById(localId);
});

/// Pagination and network fetch state for the contacts list.
class ContactsPaginationState {
  const ContactsPaginationState({
    this.isInitialLoading = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.initialError,
    this.isOfflineError = false,
    this.paginationError,
    this.nextSkip = 0,
    this.totalRemote,
    this.hasMore = true,
  });

  final bool isInitialLoading;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? initialError;
  final bool isOfflineError;
  final String? paginationError;
  final int nextSkip;
  final int? totalRemote;
  final bool hasMore;

  ContactsPaginationState copyWith({
    bool? isInitialLoading,
    bool? isLoadingMore,
    bool? isRefreshing,
    String? initialError,
    bool clearInitialError = false,
    bool? isOfflineError,
    String? paginationError,
    bool clearPaginationError = false,
    int? nextSkip,
    int? totalRemote,
    bool? hasMore,
  }) {
    return ContactsPaginationState(
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      initialError:
          clearInitialError ? null : (initialError ?? this.initialError),
      isOfflineError: isOfflineError ?? this.isOfflineError,
      paginationError: clearPaginationError
          ? null
          : (paginationError ?? this.paginationError),
      nextSkip: nextSkip ?? this.nextSkip,
      totalRemote: totalRemote ?? this.totalRemote,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

/// Manages initial load, infinite scroll pagination, and pull-to-refresh.
final contactsListControllerProvider =
    NotifierProvider<ContactsListController, ContactsPaginationState>(
  ContactsListController.new,
);

class ContactsListController extends Notifier<ContactsPaginationState> {
  static const int pageSize = 20;
  bool _hasTriggeredInitial = false;

  @override
  ContactsPaginationState build() {
    _hasTriggeredInitial = false;
    return const ContactsPaginationState();
  }

  /// Fetches page 1 once when the list is first displayed.
  Future<void> ensureInitialized() async {
    if (_hasTriggeredInitial) return;
    _hasTriggeredInitial = true;
    await loadInitial();
  }

  /// Loads page 1 from the remote API and caches it in Drift.
  Future<void> loadInitial() async {
    state = state.copyWith(
      isInitialLoading: true,
      clearInitialError: true,
      isOfflineError: false,
      clearPaginationError: true,
    );

    try {
      final total = await ref
          .read(contactsRepositoryProvider)
          .fetchNextPage(limit: pageSize, skip: 0);
      if (!ref.mounted) return;
      state = state.copyWith(
        isInitialLoading: false,
        nextSkip: pageSize,
        totalRemote: total,
        hasMore: pageSize < total,
      );
    } on NetworkFailure catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isInitialLoading: false,
        initialError: e.message,
        isOfflineError: true,
      );
    } on AppFailure catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isInitialLoading: false,
        initialError: e.message,
        isOfflineError: false,
      );
    }
  }

  /// Loads the next page for infinite scroll, preserving loaded contacts on error.
  Future<void> loadNextPage() async {
    if (state.isInitialLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }

    state = state.copyWith(
      isLoadingMore: true,
      clearPaginationError: true,
    );

    final skip = state.nextSkip;
    try {
      final total = await ref
          .read(contactsRepositoryProvider)
          .fetchNextPage(limit: pageSize, skip: skip);
      if (!ref.mounted) return;
      final newSkip = skip + pageSize;
      state = state.copyWith(
        isLoadingMore: false,
        nextSkip: newSkip,
        totalRemote: total,
        hasMore: newSkip < total,
      );
    } on AppFailure catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingMore: false,
        paginationError: e.message,
      );
    }
  }

  /// Refreshes page 1 via pull-to-refresh. Returns an error message if it fails.
  Future<String?> refresh() async {
    state = state.copyWith(
      isRefreshing: true,
      clearPaginationError: true,
    );

    try {
      final total = await ref
          .read(contactsRepositoryProvider)
          .refreshContacts(limit: pageSize);
      if (!ref.mounted) return null;
      final nextSkip = max(state.nextSkip, pageSize);
      state = state.copyWith(
        isRefreshing: false,
        clearInitialError: true,
        isOfflineError: false,
        nextSkip: nextSkip,
        totalRemote: total,
        hasMore: nextSkip < total,
      );
      return null;
    } on NetworkFailure catch (e) {
      if (!ref.mounted) return e.message;
      state = state.copyWith(
        isRefreshing: false,
        initialError: e.message,
        isOfflineError: true,
      );
      return e.message;
    } on AppFailure catch (e) {
      if (!ref.mounted) return e.message;
      state = state.copyWith(
        isRefreshing: false,
        initialError: e.message,
        isOfflineError: false,
      );
      return e.message;
    }
  }
}
