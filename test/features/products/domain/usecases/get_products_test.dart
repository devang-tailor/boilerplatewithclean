import 'package:cleandemowithbloc/core/usecases/usecase.dart';
import 'package:cleandemowithbloc/features/products/domain/entities/product.dart';
import 'package:cleandemowithbloc/features/products/domain/repositories/product_repository.dart';
import 'package:cleandemowithbloc/features/products/domain/usecases/get_products.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late GetProducts usecase;
  late MockProductRepository repository;

  setUp(() {
    repository = MockProductRepository();
    usecase = GetProducts(repository);
  });

  const products = [
    Product(
      id: '1',
      name: 'Wireless Headphones',
      price: 59.99,
      category: 'Electronics',
      inStock: true,
    ),
  ];

  test('returns products from the repository', () async {
    when(() => repository.getProducts())
        .thenAnswer((_) async => const Right(products));

    final result = await usecase(const NoParams());

    expect(result, const Right(products));
    verify(() => repository.getProducts()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
