import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../entities/product_input.dart';
import '../repositories/product_repository.dart';

/// Creates a product from a [ProductInput]. Template for a single-argument
/// usecase: the input type *is* the `Params`, no wrapper class needed.
class CreateProduct implements UseCase<Product, ProductInput> {
  final ProductRepository repository;
  const CreateProduct(this.repository);

  @override
  Future<Either<Failure, Product>> call(ProductInput params) =>
      repository.createProduct(params);
}
