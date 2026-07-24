import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Fetches the full product list. Template for a no-argument usecase: use
/// [NoParams] and delegate straight to the matching repository method.
class GetProducts implements UseCase<List<Product>, NoParams> {
  final ProductRepository repository;
  const GetProducts(this.repository);

  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) =>
      repository.getProducts();
}
