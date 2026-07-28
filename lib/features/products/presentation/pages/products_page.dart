import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../users/presentation/pages/users_page.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_state.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_sheet.dart';

/// Feature entry point. Owns the [ProductBloc] (created once here via
/// `BlocProvider`, resolved through the service locator, disposed
/// automatically when this widget leaves the tree) and kicks off the
/// initial [ProductBloc.loadProducts] call. Everything below reads the
/// bloc via `context.read`/`BlocConsumer` — no widget below this one
/// creates or owns state of its own beyond local form state.
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductBloc>()..loadProducts(),
      child: const _ProductsView(),
    );
  }
}

/// Confirms via dialog, then shows a blocking spinner while
/// [ProductBloc.removeProduct] is in flight — the only mutation here
/// without its own inline loading UI (add/edit use the form sheet's
/// submit-button spinner instead).
Future<void> _confirmDelete(BuildContext context, Product product) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete product'),
      content: Text('Remove "${product.name}" permanently?'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text('Delete',
              style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    final bloc = context.read<ProductBloc>();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    await bloc.removeProduct(product.id);
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}

/// Scaffold + the two pieces that actually render state:
/// [_SearchAndFilterBar] and [_ProductList]. `BlocConsumer` both rebuilds
/// on every state change (`builder`) and reacts once per failure
/// (`listener`, gated by `listenWhen` so it only fires on new failures, not
/// every rebuild) — that split is why a snackbar shows the error while the
/// rest of the UI keeps rendering normally underneath it.
class _ProductsView extends StatelessWidget {
  const _ProductsView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Users',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UsersPage()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: bloc.loadProducts,
        child: BlocConsumer<ProductBloc, ProductState>(
          listenWhen: (previous, current) =>
              current.status == ProductStatus.failure &&
              current.errorMessage != null,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          },
          builder: (context, state) {
            return Column(
              children: [
                _SearchAndFilterBar(state: state),
                Expanded(child: _ProductList(state: state)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ProductFormSheet.show(
          context,
          onSubmit: bloc.addProduct,
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
    );
  }
}

/// Search field + category/in-stock filter chips. Purely presentational:
/// every control writes straight to the bloc (`bloc.search`,
/// `bloc.filterByCategory`, ...) and reads its selected/checked state back
/// from [ProductState] — no local widget state to keep in sync.
class _SearchAndFilterBar extends StatelessWidget {
  final ProductState state;
  const _SearchAndFilterBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductBloc>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search products…',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: bloc.search,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: state.categoryFilter == null,
                  onSelected: (_) => bloc.filterByCategory(null),
                ),
                const SizedBox(width: 8),
                ...state.categories.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(c),
                        selected: state.categoryFilter == c,
                        onSelected: (_) => bloc.filterByCategory(c),
                      ),
                    )),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('In stock only'),
                  selected: state.inStockOnly,
                  onSelected: bloc.toggleInStockOnly,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders one of four mutually-exclusive states, checked in order:
/// full-screen spinner (first load), full-screen error + retry (load
/// failed with nothing to show), empty-search message, or the list itself.
/// A background refresh (products already loaded) intentionally does *not*
/// show the full-screen spinner — `RefreshIndicator`'s own spinner covers
/// that case instead, so the list doesn't visually blank out on pull-to-
/// refresh.
class _ProductList extends StatelessWidget {
  final ProductState state;
  const _ProductList({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.status == ProductStatus.loading &&
        state.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == ProductStatus.failure && state.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(state.errorMessage ?? 'Something went wrong'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: context.read<ProductBloc>().loadProducts,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final products = state.filteredProducts;
    if (products.isEmpty) {
      return const Center(child: Text('No products match your search.'));
    }

    final bloc = context.read<ProductBloc>();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96, top: 4),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          onEdit: () => ProductFormSheet.show(
            context,
            initial: product,
            onSubmit: (input) => bloc.editProduct(product.id, input),
          ),
          onDelete: () => _confirmDelete(context, product),
        );
      },
    );
  }
}
