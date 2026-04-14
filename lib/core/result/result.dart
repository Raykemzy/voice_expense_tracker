import 'package:voice_expense_tracker/core/errors/app_errors.dart';

/// Sealed Result type for functional error handling.
///
/// Every use-case and repository method returns `Result<T>` instead
/// of throwing. Callers pattern-match with `switch` or use the
/// convenience getters.
sealed class Result<T> {
  const Result();

  /// True when the operation succeeded.
  bool get isSuccess => this is Success<T>;

  /// True when the operation failed.
  bool get isFailure => this is Failure<T>;

  /// Returns the value if [Success], otherwise `null`.
  T? get valueOrNull => switch (this) {
    Success(:final value) => value,
    Failure() => null,
  };

  /// Returns the error if [Failure], otherwise `null`.
  AppError? get errorOrNull => switch (this) {
    Success() => null,
    Failure(:final error) => error,
  };

  /// Maps the success value to a new type.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success(:final value) => Success(transform(value)),
    Failure(:final error) => Failure(error),
  };

  /// Flat-maps the success value.
  Result<R> flatMap<R>(Result<R> Function(T value) transform) => switch (this) {
    Success(:final value) => transform(value),
    Failure(:final error) => Failure(error),
  };

  /// Calls [onSuccess] or [onFailure] depending on the state.
  R when<R>({
    required R Function(T value) success,
    required R Function(AppError error) failure,
  }) =>
      switch (this) {
        Success(:final value) => success(value),
        Failure(:final error) => failure(error),
      };
}

/// Represents a successful result containing [value].
final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;

  @override
  String toString() => 'Success($value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Represents a failed result containing [error].
final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final AppError error;

  @override
  String toString() => 'Failure($error)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure<T> && other.error == error;

  @override
  int get hashCode => error.hashCode;
}


