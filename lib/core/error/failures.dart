/// Base failure class for error handling across all layers.
///
/// All domain-layer errors are represented as [Failure] subtypes,
/// ensuring the UI never deals with raw exceptions.
sealed class Failure {
  final String message;
  final Object? exception;

  const Failure(this.message, [this.exception]);

  @override
  String toString() => '$runtimeType: $message';
}

/// A failure originating from database operations.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, [super.exception]);
}

/// A failure originating from input validation.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// A catch-all failure for unexpected errors.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unknown error occurred', super.exception]);
}
