import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../entities/user_page.dart';

/// Domain-facing contract for user data access. [GetUsers]/[GetUser] depend
/// on this abstract type, never on `UserRepositoryImpl` directly — that's
/// what lets the data layer be swapped or mocked without touching domain or
/// presentation code.
abstract class UserRepository {
  Future<Either<Failure, UserPage>> getUsers(int page);
  Future<Either<Failure, User>> getUser(int id);
}
