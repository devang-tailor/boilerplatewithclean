import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/product_repository.dart';

/// Deletes a product by id. `Params` is `String` directly since a single
/// primitive doesn't warrant its own params class — see
/// [UpdateProductParams] for when it does.
class DeleteProduct implements UseCase<void, String> {
  final ProductRepository repository;
  const DeleteProduct(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) =>
      repository.deleteProduct(params);
}
