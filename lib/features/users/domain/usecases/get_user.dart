import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

/// Fetches a single user by id, for the detail page.
class GetUser implements UseCase<User, int> {
  final UserRepository repository;
  const GetUser(this.repository);

  @override
  Future<Either<Failure, User>> call(int params) => repository.getUser(params);
}
