/// Thrown-away-from-Exception representation of "why a usecase failed",
/// returned as the `Left` side of `Either<Failure, T>` from every
/// repository method (see `core/usecases/usecase.dart`).
///
/// Failures are the **domain layer**'s vocabulary for errors — plain data,
/// no stack traces, safe to pattern-match on and display. Add a new
/// subclass here whenever a new *kind* of failure needs distinct handling
/// (e.g. a `ValidationFailure`); don't add one just to carry a different
/// message, use the constructor argument for that.
library;

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// The backend responded but with an error (4xx/5xx, malformed payload).
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on the server']);
}

/// The request never reached the backend (offline, DNS, timeout).
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}
