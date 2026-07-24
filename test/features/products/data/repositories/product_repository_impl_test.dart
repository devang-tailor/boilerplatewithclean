import 'package:cleandemowithbloc/core/errors/exceptions.dart';
import 'package:cleandemowithbloc/core/errors/failures.dart';
import 'package:cleandemowithbloc/features/products/data/datasources/product_remote_data_source.dart';
import 'package:cleandemowithbloc/features/products/data/models/product_model.dart';
import 'package:cleandemowithbloc/features/products/data/repositories/product_repository_impl.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

void main() {
  late ProductRepositoryImpl repository;
  late MockProductRemoteDataSource remote;

  setUp(() {
    remote = MockProductRemoteDataSource();
    repository = ProductRepositoryImpl(remote);
  });

  const model = ProductModel(
    id: '1',
    name: 'Leather Notebook',
    price: 24,
    category: 'Stationery',
    inStock: true,
  );

  group('getProducts', () {
    test('returns Right(products) on success', () async {
      when(() => remote.getProducts()).thenAnswer((_) async => [model]);

      final result = await repository.getProducts();

      expect(result.getOrElse(() => []), [model]);
    });

    test('returns Left(ServerFailure) when data source throws', () async {
      when(() => remote.getProducts()).thenThrow(const ServerException());

      final result = await repository.getProducts();

      expect(result, isA<Left<Failure, dynamic>>());
    });
  });
}
