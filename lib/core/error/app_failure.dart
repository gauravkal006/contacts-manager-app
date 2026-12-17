/// Typed domain failures mapped from network, server, or database errors.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.isRetryable = false});

  final String message;
  final bool isRetryable;

  @override
  String toString() => '$runtimeType: $message';
}

/// Device is offline or cannot reach the server.
final class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message = 'No internet connection. Check your network and try again.',
  ]) : super(isRetryable: true);
}

/// Request timed out while waiting for the server.
final class TimeoutFailure extends AppFailure {
  const TimeoutFailure([
    super.message = 'The request timed out. Please try again.',
  ]) : super(isRetryable: true);
}

/// Request was intentionally cancelled (e.g. superseded search query).
final class CancelledFailure extends AppFailure {
  const CancelledFailure([super.message = 'Request cancelled.'])
      : super(isRetryable: false);
}

/// Server returned an unexpected HTTP status code or malformed payload.
final class ServerFailure extends AppFailure {
  const ServerFailure(
    super.message, {
    this.statusCode,
    super.isRetryable = false,
  });

  final int? statusCode;
}

/// Requested entity does not exist locally or remotely.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.message = 'Contact not found.'])
      : super(isRetryable: false);
}

/// Unexpected local database or serialization failure.
final class DatabaseFailure extends AppFailure {
  const DatabaseFailure([super.message = 'Local storage error.'])
      : super(isRetryable: false);
}

/// Catch-all failure for unexpected errors.
final class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'An unexpected error occurred.'])
      : super(isRetryable: true);
}
