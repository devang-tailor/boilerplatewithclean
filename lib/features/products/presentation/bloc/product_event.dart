import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../domain/entities/product_input.dart';

/// Every intent the UI can express to [ProductBloc]. One class per user
/// action, matching the `on<Event>` handlers registered in the bloc's
/// constructor.
///
/// Several events carry a `Completer` (see [ProductAdded], [ProductEdited],
/// [ProductRemoved], [LoadProducts]). That's not standard bloc practice —
/// events are normally fire-and-forget — but the UI here needs a
/// `Future<bool>` result synchronously at the call site (e.g. "did the add
/// succeed, should the form sheet close?"). The bloc's public methods
/// (`ProductBloc.addProduct`, etc.) create the completer, dispatch the
/// event, and return `completer.future`; the matching handler resolves it
/// after emitting. If you don't need a result, skip the completer — see
/// [ProductSearchChanged] for the plain fire-and-forget shape.
abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Triggers [GetProducts]. Optional completer lets callers (e.g.
/// `RefreshIndicator.onRefresh`) await the fetch finishing.
class LoadProducts extends ProductEvent {
  final Completer<void>? completer;

  const LoadProducts({this.completer});
}

/// Fire-and-forget event: updates `state.searchQuery` synchronously, no
/// usecase involved, no completer needed.
class ProductSearchChanged extends ProductEvent {
  final String query;

  const ProductSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class ProductCategoryFilterChanged extends ProductEvent {
  final String? category;

  const ProductCategoryFilterChanged(this.category);

  @override
  List<Object?> get props => [category];
}

class ProductInStockOnlyToggled extends ProductEvent {
  final bool value;

  const ProductInStockOnlyToggled(this.value);

  @override
  List<Object?> get props => [value];
}

/// Triggers [CreateProduct]. `completer` resolves `true`/`false` for
/// success/failure — see [ProductFormSheet] for how the result closes the
/// sheet only on success.
class ProductAdded extends ProductEvent {
  final ProductInput input;
  final Completer<bool> completer;

  const ProductAdded(this.input, this.completer);

  @override
  List<Object?> get props => [input];
}

/// Triggers [UpdateProduct] for the product with [id].
class ProductEdited extends ProductEvent {
  final String id;
  final ProductInput input;
  final Completer<bool> completer;

  const ProductEdited(this.id, this.input, this.completer);

  @override
  List<Object?> get props => [id, input];
}

/// Triggers [DeleteProduct] for the product with [id].
class ProductRemoved extends ProductEvent {
  final String id;
  final Completer<bool> completer;

  const ProductRemoved(this.id, this.completer);

  @override
  List<Object?> get props => [id];
}
