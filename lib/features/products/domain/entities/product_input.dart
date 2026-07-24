import 'package:equatable/equatable.dart';

/// Payload used to create or update a [Product].
class ProductInput extends Equatable {
  final String name;
  final double price;
  final String category;
  final bool inStock;

  const ProductInput({
    required this.name,
    required this.price,
    required this.category,
    required this.inStock,
  });

  @override
  List<Object?> get props => [name, price, category, inStock];
}
