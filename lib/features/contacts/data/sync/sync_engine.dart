import 'dart:async';
import 'dart:convert';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/pending_operation.dart';
import '../../domain/entities/sync_status.dart';
import '../datasources/local/app_database.dart';
import '../datasources/remote/contacts_remote_datasource.dart';

/// Processes the offline [PendingOperationsTable] queue in FIFO order with
/// single-flight protection, connectivity auto-resume, and exponential backoff.
class SyncEngine {
  SyncEngine({
    required AppDatabase database,
    required ContactsRemoteDataSource remoteDataSource,
    required this._networkInfo,
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 2),
    Future<void> Function(Duration)? delayFn,
  })  : _db = database,
        _remote = remoteDataSource,
        _delay = delayFn ?? Future<void>.delayed;

  final AppDatabase _db;
  final ContactsRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final int maxRetries;
  final Duration baseDelay;
  final Future<void> Function(Duration) _delay;

  final StreamController<bool> _syncingController =
      StreamController<bool>.broadcast();
  StreamSubscription<bool>? _connectivitySub;
  Future<void>? _activeSync;
  bool _disposed = false;

  /// Emits `true` when a sync pass starts and `false` when it finishes.
  Stream<bool> get isSyncingStream => _syncingController.stream;

  /// Whether a sync pass is currently running.
  bool get isSyncing => _activeSync != null;

  /// Starts listening for connectivity changes and triggers an initial sync.
  void start() {
    if (_disposed) return;
    _connectivitySub ??= _networkInfo.onConnectivityChanged.listen((connected) {
      if (connected) {
        unawaited(syncNow());
      }
    });
    unawaited(syncNow());
  }

  /// Triggers a single-flight sync pass if not already running.
  Future<void> syncNow() {
    if (_disposed) return Future<void>.value();
    final existing = _activeSync;
    if (existing != null) return existing;

    final future = _runSync();
    _activeSync = future;
    return future.whenComplete(() {
      if (identical(_activeSync, future)) {
        _activeSync = null;
      }
    });
  }

  /// Resets failed operations back to pending and runs [syncNow].
  Future<void> retryFailed() async {
    if (_disposed) return;
    await _db.resetFailedOperations();
    await syncNow();
  }

  Future<void> _runSync() async {
    if (!await _networkInfo.isConnected) return;

    _emitSyncing(true);
    try {
      final operations = await _db.getPendingOperations();
      for (final op in operations) {
        if (_disposed) break;
        if (op.retryCount >= maxRetries) continue;

        final shouldContinue = await _processOperationWithBackoff(op);
        if (!shouldContinue) {
          // Connection dropped mid-sync; preserve remaining ops for reconnect.
          break;
        }
      }
    } finally {
      _emitSyncing(false);
    }
  }

  /// Returns `true` to continue processing subsequent operations, or `false`
  /// if connectivity was lost mid-sync.
  Future<bool> _processOperationWithBackoff(PendingOperation op) async {
    var attempts = op.retryCount;

    while (!_disposed) {
      if (!await _networkInfo.isConnected) {
        return false;
      }

      try {
        await _executeOperation(op);
        await _db.removeOperation(op.id);
        return true;
      } on NetworkFailure {
        // Do not burn retries when offline; wait for connectivity to return.
        return false;
      } on AppFailure catch (failure) {
        attempts += 1;
        final isPermanentFailure =
            attempts >= maxRetries || !failure.isRetryable;
        final persistedRetryCount = isPermanentFailure ? maxRetries : attempts;
        final delay = baseDelay * (1 << (attempts - 1));
        final nextRetryAt = DateTime.now().toUtc().add(delay);

        await _db.markOperationFailed(
          op.id,
          retryCount: persistedRetryCount,
          error: failure.message,
          nextRetryAt: nextRetryAt,
        );

        if (isPermanentFailure) {
          final contact = await _db.getContactByLocalId(op.contactLocalId);
          if (contact != null) {
            await _db.upsertContact(
              contact.copyWith(syncStatus: SyncStatus.failed),
            );
          }
          return true;
        }

        await _delay(delay);
      }
    }

    return false;
  }

  Future<void> _executeOperation(PendingOperation op) async {
    final payload = jsonDecode(op.payloadJson) as Map<String, dynamic>;
    final contact = await _db.getContactByLocalId(op.contactLocalId);

    switch (op.operationType) {
      case OperationType.create:
        final created = await _remote.createContact(payload);
        if (contact != null && !contact.isDeleted) {
          await _db.upsertContact(
            contact.copyWith(
              serverId: created.id,
              syncStatus: SyncStatus.synced,
              hasLocalOverride: true,
            ),
          );
        }
      case OperationType.update:
        final serverId = contact?.serverId;
        if (serverId == null) return;
        await _remote.updateContact(serverId, payload);
        if (contact != null && !contact.isDeleted) {
          await _db.upsertContact(
            contact.copyWith(
              syncStatus: SyncStatus.synced,
              hasLocalOverride: true,
            ),
          );
        }
      case OperationType.delete:
        final serverId =
            (payload['serverId'] as num?)?.toInt() ?? contact?.serverId;
        if (serverId != null) {
          await _remote.deleteContact(serverId);
        }
        if (contact != null) {
          // Preserve isDeleted tombstone so API refreshes never restore it.
          await _db.upsertContact(
            contact.copyWith(
              syncStatus: SyncStatus.synced,
              hasLocalOverride: true,
              isDeleted: true,
            ),
          );
        }
    }
  }

  void _emitSyncing(bool value) {
    if (!_disposed && !_syncingController.isClosed) {
      _syncingController.add(value);
    }
  }

  /// Releases connectivity listeners and stream resources.
  Future<void> dispose() async {
    _disposed = true;
    await _connectivitySub?.cancel();
    await _syncingController.close();
  }
}
