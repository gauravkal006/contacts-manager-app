import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_operation.freezed.dart';

/// Type of mutation queued for background synchronization.
enum OperationType {
  create,
  update,
  delete,
}

/// Domain representation of a queued offline mutation.
@freezed
abstract class PendingOperation with _$PendingOperation {
  const factory PendingOperation({
    required int id,
    required String contactLocalId,
    required OperationType operationType,
    required String payloadJson,
    @Default(0) int retryCount,
    String? lastError,
    required DateTime createdAt,
    DateTime? nextRetryAt,
  }) = _PendingOperation;
}
