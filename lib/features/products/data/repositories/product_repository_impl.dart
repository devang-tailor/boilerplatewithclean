import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_input.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

/// Implements the domain's [ProductRepository] on top of
/// [ProductRemoteDataSource]. This is the *only* place data-layer
/// exceptions get caught and converted to [Failure]s — every method below
/// follows the same shape: call the data source, wrap success in [Right],
/// catch each known exception type and wrap it in [Left]. Copy this
/// try/catch shape for any new repository method.
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remote;
  const ProductRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    try {
      final models = await remote.getProducts();
      return Right(models);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Product>> getProduct(String id) async {
    try {
      final model = await remote.getProduct(id);
      return Right(model);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Product>> createProduct(ProductInput input) async {
    try {
      final model = await remote.createProduct(input);
      return Right(model);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Product>> updateProduct(
      String id, ProductInput input) async {
    try {
      final model = await remote.updateProduct(id, input);
      return Right(model);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(String id) async {
    try {
      await remote.deleteProduct(id);
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
