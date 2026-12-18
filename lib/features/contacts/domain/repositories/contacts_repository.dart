import '../entities/contact.dart';
import '../entities/pending_operation.dart';

/// Domain repository contract for offline-first contact management.
///
/// All UI reads come from the local database streams; remote calls only
/// hydrate/refresh the local store or synchronize queued mutations.
abstract interface class ContactsRepository {
  /// Watches all visible (non-deleted) contacts from the local database.
  Stream<List<Contact>> watchContacts();

  /// Watches visible contacts matching [query] from the local database.
  Stream<List<Contact>> watchSearchContacts(String query);

  /// Watches a single visible contact by [localId].
  Stream<Contact?> watchContactById(String localId);

  /// Watches all queued offline operations.
  Stream<List<PendingOperation>> watchPendingOperations();

  /// Fetches a page of contacts from the remote API and caches them locally.
  /// Returns the total number of remote contacts reported by the API.
  Future<int> fetchNextPage({required int limit, required int skip});

  /// Refreshes the first page of contacts from the remote API without
  /// overwriting unsynced local changes, local overrides, or deleted tombstones.
  Future<int> refreshContacts({int limit = 20});

  /// Optionally queries the remote search endpoint and caches matches locally.
  /// If [isStale] returns `true` after the request completes, caching is skipped.
  Future<void> searchRemoteAndCache(
    String query, {
    bool Function()? isStale,
  });

  /// Creates a contact locally and queues it for sync.
  Future<Contact> createContact({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? company,
    String? jobTitle,
  });

  /// Updates an existing contact locally and queues/coalesces its sync op.
  Future<Contact> updateContact(Contact contact);

  /// Deletes a contact locally (hard-delete if never synced, tombstone + queue
  /// if previously synced).
  Future<void> deleteContact(String localId);

  /// Processes all pending offline operations in order.
  Future<void> syncPendingOperations();
}
