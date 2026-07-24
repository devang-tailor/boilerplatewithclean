import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../entities/product_input.dart';
import '../repositories/product_repository.dart';

/// Template for a multi-argument usecase: when `Params` needs more than
/// one value, bundle them in an [Equatable] params class instead of
/// widening [UseCase] to take multiple arguments.
class UpdateProductParams extends Equatable {
  final String id;
  final ProductInput input;
  const UpdateProductParams({required this.id, required this.input});

  @override
  List<Object?> get props => [id, input];
}

class UpdateProduct implements UseCase<Product, UpdateProductParams> {
  final ProductRepository repository;
  const UpdateProduct(this.repository);

  @override
  Future<Either<Failure, Product>> call(UpdateProductParams params) =>
      repository.updateProduct(params.id, params.input);
}
