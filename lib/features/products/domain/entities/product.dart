import 'package:equatable/equatable.dart';

/// The domain's representation of a product — the type usecases,
/// repositories, and UI all speak in. Deliberately backend-agnostic: no
/// JSON keys, no API nullability quirks, just the fields the app needs.
///
/// `ProductModel` (`data/models/product_model.dart`) extends this and adds
/// JSON (de)serialization; that's the only place API shape leaks in.
class Product extends Equatable {
  final String id;
  final String name;
  final double price;
  final String category;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.inStock,
  });

  @override
  List<Object?> get props => [id, name, price, category, inStock];
}
