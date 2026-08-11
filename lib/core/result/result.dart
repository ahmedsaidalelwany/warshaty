import 'package:warshaty/core/error/failures.dart';

/// A discriminated union representing either a successful value or a failure.
///
/// Used across all layers to propagate errors without raw try/catch leaking
/// into the UI. Replaces the need for `dartz Either`.
sealed class Result<T> {
  const Result();

  /// Returns `true` if this is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Returns `true` if this is an [Error].
  bool get isError => this is Error<T>;

  /// Applies [onSuccess] if [Success], or [onError] if [Error].
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) error,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      Error<T>(:final failure) => error(failure),
    };
  }

  /// Returns the success value, or `null` if this is an [Error].
  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        Error<T>() => null,
      };

  /// Returns the failure, or `null` if this is a [Success].
  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        Error<T>(:final failure) => failure,
      };
}

/// Represents a successful result containing [data].
class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

/// Represents an error result containing a [failure].
class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}
