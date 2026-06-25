import 'package:equatable/equatable.dart';

/// Base class for all failures in the app.
/// Used with [dartz]'s Either type to represent error states
/// without throwing exceptions across architecture boundaries.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'A database error occurred.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'A local cache error occurred.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Requested item was not found.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input provided.']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}
