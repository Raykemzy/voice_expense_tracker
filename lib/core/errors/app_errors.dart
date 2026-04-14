/// Base class for all typed application errors.
sealed class AppError {
  const AppError({required this.message, this.cause});
  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

// ── Network Errors ──────────────────────────────────────────────

/// Device is offline or the server is unreachable.
final class NetworkError extends AppError {
  const NetworkError({super.message = 'No internet connection', super.cause});
}

/// HTTP request returned a non-2xx status.
final class ServerError extends AppError {
  const ServerError({
    required this.statusCode,
    super.message = 'Server error',
    super.cause,
  });
  final int statusCode;

  @override
  String toString() => 'ServerError($statusCode): $message';
}

/// Request timed out.
final class TimeoutError extends AppError {
  const TimeoutError({super.message = 'Request timed out', super.cause});
}

// ── Local Storage Errors ────────────────────────────────────────

/// A read/write to the local database failed.
final class StorageError extends AppError {
  const StorageError({super.message = 'Local storage error', super.cause});
}

// ── Voice / Audio Errors ────────────────────────────────────────

/// Microphone permission was denied.
final class PermissionDeniedError extends AppError {
  const PermissionDeniedError({
    super.message = 'Microphone permission denied',
    super.cause,
  });
}

/// Recording or playback failed.
final class RecordingError extends AppError {
  const RecordingError({super.message = 'Recording failed', super.cause});
}

// ── Parsing Errors ──────────────────────────────────────────────

/// Transcription (Whisper) failed.
final class TranscriptionError extends AppError {
  const TranscriptionError({
    super.message = 'Transcription failed',
    super.cause,
  });
}

/// LLM expense parsing returned unusable data.
final class ParseError extends AppError {
  const ParseError({super.message = 'Could not parse expense', super.cause});
}

// ── Sync Errors ─────────────────────────────────────────────────

/// A sync attempt failed after retries.
final class SyncError extends AppError {
  const SyncError({super.message = 'Sync failed', super.cause});
}

// ── Generic / Unexpected ────────────────────────────────────────

/// Catch-all for truly unexpected errors.
final class UnexpectedError extends AppError {
  const UnexpectedError({
    super.message = 'An unexpected error occurred',
    super.cause,
  });
}
