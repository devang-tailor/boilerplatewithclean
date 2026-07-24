import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';
import '../../domain/entities/product_input.dart';

/// Bottom sheet form used for both creating and editing a [Product].
///
/// Bloc-agnostic by design: it never imports `ProductBloc`, only takes an
/// [onSubmit] callback shaped `Future<bool> Function(ProductInput)`. The
/// caller (`products_page.dart`) passes `bloc.addProduct` or
/// `(input) => bloc.editProduct(id, input)` — the `bool` result is what
/// tells this widget whether to close itself (see [_submit]). This keeps
/// the widget reusable/testable without a bloc in scope.
class ProductFormSheet extends StatefulWidget {
  final Product? initial;
  final Future<bool> Function(ProductInput input) onSubmit;

  const ProductFormSheet({super.key, this.initial, required this.onSubmit});

  static Future<void> show(
    BuildContext context, {
    Product? initial,
    required Future<bool> Function(ProductInput input) onSubmit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ProductFormSheet(initial: initial, onSubmit: onSubmit),
      ),
    );
  }

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _categoryController;
  late bool _inStock;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController =
        TextEditingController(text: p != null ? p.price.toString() : '');
    _categoryController = TextEditingController(text: p?.category ?? '');
    _inStock = p?.inStock ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  /// `_submitting` drives the button's own spinner — this is the form's
  /// local "is my one API call in flight" loading state, separate from
  /// (and simpler than) the bloc's global [ProductStatus]. The sheet only
  /// pops on `success`, so a failed submit leaves the form open with its
  /// entered values intact for the user to retry.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final input = ProductInput(
      name: _nameController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      category: _categoryController.text.trim(),
      inStock: _inStock,
    );
    final success = await widget.onSubmit(input);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isEditing ? 'Edit product' : 'New product',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Price is required';
                if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Category is required' : null,
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('In stock'),
              value: _inStock,
              onChanged: (v) => setState(() => _inStock = v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditing ? 'Save changes' : 'Add product'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
