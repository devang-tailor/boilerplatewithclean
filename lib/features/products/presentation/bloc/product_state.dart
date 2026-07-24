import 'package:equatable/equatable.dart';

import '../../domain/entities/product.dart';

/// Lifecycle of the last [LoadProducts]/mutation call.
/// `initial` -> nothing fetched yet. `loading` -> a call is in flight (the
/// UI only shows a full-screen spinner for this when [ProductState.products]
/// is still empty; otherwise it's a background refresh). `success`/
/// `failure` -> outcome of the last call, paired with
/// [ProductState.errorMessage] on failure.
enum ProductStatus { initial, loading, success, failure }

/// The single state object [ProductBloc] emits. One class holds
/// everything the UI needs to render — the raw data (`products`) plus the
/// current view controls (`searchQuery`, `categoryFilter`, `inStockOnly`)
/// — rather than splitting UI-filter state into local widget state, so a
/// `BlocBuilder` rebuild is always enough.
class ProductState extends Equatable {
  final ProductStatus status;
  final List<Product> products;
  final String searchQuery;
  final String? categoryFilter;
  final bool inStockOnly;
  final String? errorMessage;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.searchQuery = '',
    this.categoryFilter,
    this.inStockOnly = false,
    this.errorMessage,
  });

  /// Distinct categories present in `products`, for building filter chips.
  /// Derived, not stored — one less thing to keep in sync on every mutation.
  List<String> get categories =>
      products.map((p) => p.category).toSet().toList()..sort();

  /// `products` narrowed by the current search/filter/in-stock controls.
  /// Filtering is done here (in the state) rather than in the bloc or the
  /// widget, so it recomputes automatically whenever any of the four inputs
  /// change, with a single source of truth for "what does the list show".
  List<Product> get filteredProducts {
    return products.where((p) {
      final matchesQuery =
          p.name.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory =
          categoryFilter == null || p.category == categoryFilter;
      final matchesStock = !inStockOnly || p.inStock;
      return matchesQuery && matchesCategory && matchesStock;
    }).toList();
  }

  /// Standard Equatable-state `copyWith`, with one deliberate exception:
  /// `categoryFilter` can't distinguish "leave unchanged" from "clear it"
  /// using `??` alone (both look like "no value passed"), so
  /// `clearCategoryFilter` exists as an explicit flag for that one case.
  /// `errorMessage` is intentionally *not* defaulted to `this.errorMessage`
  /// — every `copyWith` call clears it unless explicitly passed, so a stale
  /// error can't linger into an unrelated later state.
  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    String? searchQuery,
    String? categoryFilter,
    bool clearCategoryFilter = false,
    bool? inStockOnly,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter:
          clearCategoryFilter ? null : (categoryFilter ?? this.categoryFilter),
      inStockOnly: inStockOnly ?? this.inStockOnly,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        searchQuery,
        categoryFilter,
        inStockOnly,
        errorMessage,
      ];
}
