import '../../domain/entities/product.dart';
import '../../domain/entities/product_input.dart';

/// The data layer's [Product]: same fields, plus JSON (de)serialization
/// tied to this specific backend's response/request shape. Extending
/// [Product] (rather than wrapping it) means a `ProductModel` can be used
/// anywhere a `Product` is expected, so the domain/presentation layers
/// never need to know this subclass exists.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.category,
    required super.inStock,
  });

  /// [record] is a single record object: `{id, ..., data: {name, price, ...}}`.
  factory ProductModel.fromJson(Map<String, dynamic> record) {
    final data = record['data'] as Map<String, dynamic>;
    return ProductModel(
      id: record['id'] as String,
      name: data['name'] as String,
      price: (data['price'] as num).toDouble(),
      category: data['category'] as String,
      inStock: data['in_stock'] as bool,
    );
  }

  static Map<String, dynamic> toRequestBody(ProductInput input) => {
        'data': {
          'name': input.name,
          'price': input.price,
          'category': input.category,
          'in_stock': input.inStock,
        },
      };
}
