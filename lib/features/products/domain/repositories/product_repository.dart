import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/product.dart';
import '../entities/product_input.dart';

/// Domain-facing contract for product data access. Usecases depend on this
/// abstract type, never on `ProductRepositoryImpl` directly — that's what
/// lets the data layer (Dio, REST, JSON) be swapped or mocked without
/// touching domain or presentation code.
///
/// Every method returns `Either<Failure, T>` instead of throwing: the
/// implementation (`data/repositories/product_repository_impl.dart`) is
/// responsible for catching data-layer exceptions and converting them to
/// `Failure`s here, so nothing above this layer ever needs a try/catch.
abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> getProduct(String id);
  Future<Either<Failure, Product>> createProduct(ProductInput input);
  Future<Either<Failure, Product>> updateProduct(String id, ProductInput input);
  Future<Either<Failure, void>> deleteProduct(String id);
}
