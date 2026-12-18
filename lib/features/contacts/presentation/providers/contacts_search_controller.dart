import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/contact.dart';
import 'contacts_providers.dart';

/// Search bar and remote-hydration state.
class ContactsSearchState {
  const ContactsSearchState({
    this.rawQuery = '',
    this.debouncedQuery = '',
    this.isSearchingRemote = false,
  });

  final String rawQuery;
  final String debouncedQuery;
  final bool isSearchingRemote;

  bool get isSearching => debouncedQuery.trim().isNotEmpty;

  ContactsSearchState copyWith({
    String? rawQuery,
    String? debouncedQuery,
    bool? isSearchingRemote,
  }) {
    return ContactsSearchState(
      rawQuery: rawQuery ?? this.rawQuery,
      debouncedQuery: debouncedQuery ?? this.debouncedQuery,
      isSearchingRemote: isSearchingRemote ?? this.isSearchingRemote,
    );
  }
}

/// Manages 350 ms debounced search and ignores stale remote responses.
final contactsSearchControllerProvider =
    NotifierProvider<ContactsSearchController, ContactsSearchState>(
  ContactsSearchController.new,
);

/// Watches either all contacts or local search matches depending on [debouncedQuery].
final visibleContactsStreamProvider = StreamProvider<List<Contact>>((ref) {
  final debouncedQuery = ref.watch(
    contactsSearchControllerProvider.select((s) => s.debouncedQuery),
  );
  final repository = ref.watch(contactsRepositoryProvider);
  if (debouncedQuery.trim().isEmpty) {
    return repository.watchContacts();
  }
  return repository.watchSearchContacts(debouncedQuery);
});

class ContactsSearchController extends Notifier<ContactsSearchState> {
  static const Duration debounceDuration = Duration(milliseconds: 350);

  Timer? _debounceTimer;
  int _activeRequestId = 0;

  @override
  ContactsSearchState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
      _activeRequestId++;
    });
    _activeRequestId = 0;
    return const ContactsSearchState();
  }

  /// Handles search input changes with a 350 ms debounce.
  void onQueryChanged(String value) {
    _debounceTimer?.cancel();

    if (value.trim().isEmpty) {
      _activeRequestId++;
      state = ContactsSearchState(
        rawQuery: value,
        debouncedQuery: '',
        isSearchingRemote: false,
      );
      return;
    }

    state = state.copyWith(rawQuery: value);
    _debounceTimer = Timer(debounceDuration, () {
      _commitSearch(value);
    });
  }

  /// Immediately clears the search query and cancels any pending work.
  void clearSearch() {
    _debounceTimer?.cancel();
    _activeRequestId++;
    state = const ContactsSearchState();
  }

  /// Re-runs remote search for the current debounced query (used by pull-to-refresh).
  Future<void> refreshCurrentSearch() async {
    final query = state.debouncedQuery.trim();
    if (query.isEmpty) return;
    final requestId = ++_activeRequestId;
    await _runRemoteSearch(query, requestId);
  }

  Future<void> _commitSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final requestId = ++_activeRequestId;
    state = state.copyWith(debouncedQuery: trimmed);
    await _runRemoteSearch(trimmed, requestId);
  }

  Future<void> _runRemoteSearch(String query, int requestId) async {
    state = state.copyWith(isSearchingRemote: true);
    try {
      await ref.read(contactsRepositoryProvider).searchRemoteAndCache(
            query,
            isStale: () => !ref.mounted || requestId != _activeRequestId,
          );
    } on AppFailure {
      // Offline / remote search errors fall back silently to local DB results.
    } finally {
      if (ref.mounted && requestId == _activeRequestId) {
        state = state.copyWith(isSearchingRemote: false);
      }
    }
  }
}
