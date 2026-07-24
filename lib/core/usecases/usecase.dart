/// Base contract every domain usecase implements: one callable class per
/// user action, taking a single `Params` object and returning
/// `Either<Failure, Type>` (dartz's `Left` = failure, `Right` = success).
///
/// Why a class instead of a plain function: it's injectable via
/// `core/di/injection_container.dart` (`sl.registerLazySingleton(() =>
/// GetProducts(sl()))`) and mockable in tests. See
/// `features/products/domain/usecases/*.dart` for the concrete pattern to
/// copy for a new feature: one file, one class, implements `UseCase<Result,
/// Params>`, `call()` delegates straight to the repository.
library;

import 'package:dartz/dartz.dart';

import '../errors/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Use as the `Params` type for usecases that take no arguments (e.g.
/// `GetProducts(NoParams())`), instead of `void` — dartz's `call()` needs a
/// real value to pass, and this documents "intentionally no input" better
/// than a nullable type would.
class NoParams {
  const NoParams();
}
