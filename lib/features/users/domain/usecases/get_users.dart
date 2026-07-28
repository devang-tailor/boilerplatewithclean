import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_page.dart';
import '../repositories/user_repository.dart';

/// Fetches one page of users. `params` is the 1-based page number.
class GetUsers implements UseCase<UserPage, int> {
  final UserRepository repository;
  const GetUsers(this.repository);

  @override
  Future<Either<Failure, UserPage>> call(int params) =>
      repository.getUsers(params);
}
