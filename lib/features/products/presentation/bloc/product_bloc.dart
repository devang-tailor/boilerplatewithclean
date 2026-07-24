import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/product_input.dart';
import '../../domain/usecases/create_product.dart';
import '../../domain/usecases/delete_product.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/update_product.dart';
import 'product_event.dart';
import 'product_state.dart';

/// Feature's single Bloc: converts [ProductEvent]s into [ProductState]s by
/// delegating to the domain usecases below. Registered as a factory in
/// `core/di/injection_container.dart` and provided to the widget tree once,
/// at the top of `ProductsPage`, via `BlocProvider`.
///
/// Template for a new feature's bloc:
/// 1. One constructor param per usecase the feature needs (injected, not
///    constructed here — keeps the bloc testable with fake usecases).
/// 2. Register one `on<Event>(handler)` per event in the constructor body.
/// 3. Expose plain public methods (`loadProducts`, `search`, ...) that wrap
///    `add(Event(...))` — widgets call these, never `add()` directly. This
///    keeps the event/completer plumbing out of the UI layer and gives call
///    sites a normal-looking async API.
/// 4. Each `_onX` handler awaits its usecase, then `result.fold(...)` to
///    emit either a failure state or a success state.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  final CreateProduct createProduct;
  final UpdateProduct updateProduct;
  final DeleteProduct deleteProduct;

  ProductBloc({
    required this.getProducts,
    required this.createProduct,
    required this.updateProduct,
    required this.deleteProduct,
  }) : super(const ProductState()) {
    on<LoadProducts>(_onLoadProducts);
    on<ProductSearchChanged>(_onSearchChanged);
    on<ProductCategoryFilterChanged>(_onCategoryFilterChanged);
    on<ProductInStockOnlyToggled>(_onInStockOnlyToggled);
    on<ProductAdded>(_onProductAdded);
    on<ProductEdited>(_onProductEdited);
    on<ProductRemoved>(_onProductRemoved);
  }

  // --- Public API — what widgets call. Each of these hides the
  // add-event-then-await-a-completer plumbing described above the class. --

  Future<void> loadProducts() {
    final completer = Completer<void>();
    add(LoadProducts(completer: completer));
    return completer.future;
  }

  void search(String query) => add(ProductSearchChanged(query));

  void filterByCategory(String? category) =>
      add(ProductCategoryFilterChanged(category));

  void toggleInStockOnly(bool value) =>
      add(ProductInStockOnlyToggled(value));

  Future<bool> addProduct(ProductInput input) {
    final completer = Completer<bool>();
    add(ProductAdded(input, completer));
    return completer.future;
  }

  Future<bool> editProduct(String id, ProductInput input) {
    final completer = Completer<bool>();
    add(ProductEdited(id, input, completer));
    return completer.future;
  }

  Future<bool> removeProduct(String id) {
    final completer = Completer<bool>();
    add(ProductRemoved(id, completer));
    return completer.future;
  }

  // --- Event handlers — registered with `on<Event>` above. Each awaits its
  // usecase, then folds the Either into a state emission. --------------

  Future<void> _onLoadProducts(
      LoadProducts event, Emitter<ProductState> emit) async {
    emit(state.copyWith(status: ProductStatus.loading));
    final result = await getProducts(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        status: ProductStatus.failure,
        errorMessage: failure.message,
      )),
      (products) => emit(state.copyWith(
        status: ProductStatus.success,
        products: products,
      )),
    );
    event.completer?.complete();
  }

  void _onSearchChanged(
      ProductSearchChanged event, Emitter<ProductState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onCategoryFilterChanged(
      ProductCategoryFilterChanged event, Emitter<ProductState> emit) {
    emit(state.copyWith(
      categoryFilter: event.category,
      clearCategoryFilter: event.category == null,
    ));
  }

  void _onInStockOnlyToggled(
      ProductInStockOnlyToggled event, Emitter<ProductState> emit) {
    emit(state.copyWith(inStockOnly: event.value));
  }

  Future<void> _onProductAdded(
      ProductAdded event, Emitter<ProductState> emit) async {
    final result = await createProduct(event.input);
    result.fold(
      (failure) {
        emit(state.copyWith(
          status: ProductStatus.failure,
          errorMessage: failure.message,
        ));
        event.completer.complete(false);
      },
      (product) {
        emit(state.copyWith(products: [...state.products, product]));
        event.completer.complete(true);
      },
    );
  }

  Future<void> _onProductEdited(
      ProductEdited event, Emitter<ProductState> emit) async {
    final result = await updateProduct(
        UpdateProductParams(id: event.id, input: event.input));
    result.fold(
      (failure) {
        emit(state.copyWith(
          status: ProductStatus.failure,
          errorMessage: failure.message,
        ));
        event.completer.complete(false);
      },
      (updated) {
        emit(state.copyWith(
          products: [
            for (final p in state.products)
              if (p.id == event.id) updated else p,
          ],
        ));
        event.completer.complete(true);
      },
    );
  }

  Future<void> _onProductRemoved(
      ProductRemoved event, Emitter<ProductState> emit) async {
    final result = await deleteProduct(event.id);
    result.fold(
      (failure) {
        emit(state.copyWith(
          status: ProductStatus.failure,
          errorMessage: failure.message,
        ));
        event.completer.complete(false);
      },
      (_) {
        emit(state.copyWith(
          products: state.products.where((p) => p.id != event.id).toList(),
        ));
        event.completer.complete(true);
      },
    );
  }
}
