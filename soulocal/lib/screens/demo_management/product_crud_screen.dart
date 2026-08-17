import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/store_provider.dart';
import '../../widgets/custom_image.dart';

class ProductCrudScreen extends StatefulWidget {
  const ProductCrudScreen({super.key});

  @override
  State<ProductCrudScreen> createState() => _ProductCrudScreenState();
}

class _ProductCrudScreenState extends State<ProductCrudScreen> {
  String? _selectedStoreId;

  @override
  Widget build(BuildContext context) {
    final storeProvider = context.watch<StoreProvider>();
    final productProvider = context.watch<ProductProvider>();
    final stores = storeProvider.stores;

    if (stores.isNotEmpty && _selectedStoreId == null) {
      _selectedStoreId = stores.first.id;
    }

    final products = _selectedStoreId != null
        ? productProvider.getProductsForStore(_selectedStoreId!)
        : <ProductModel>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Product Management', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selectedStoreId != null
            ? () => _showAddEditProductDialog(context, null, _selectedStoreId!)
            : null,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Select Store Dropdown (Section 8 & 34)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Store', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedStoreId,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: stores.map((s) {
                      return DropdownMenuItem(
                        value: s.id,
                        child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStoreId = val);
                    },
                  ),
                ],
              ),
            ),
          ),

          // Products List for Selected Store
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('No products found for this store. Click Add Product to create one.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CustomImage(imageUrl: p.image, width: 54, height: 54, borderRadius: 10),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${p.unit} • ${p.category}',
                                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        Formatters.formatCurrency(p.currentPrice),
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                      ),
                                      if (p.hasDiscount) ...[
                                        const SizedBox(width: 4),
                                        Text(
                                          Formatters.formatCurrency(p.originalPrice),
                                          style: const TextStyle(
                                            decoration: TextDecoration.lineThrough,
                                            fontSize: 11,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: p.isOutOfStock ? AppColors.closedRedBg : AppColors.openGreenBg,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Stock: ${p.availableQuantity}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: p.isOutOfStock ? AppColors.closedRed : AppColors.openGreen,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
                              onPressed: () => _showAddEditProductDialog(context, p, p.storeId),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.closedRed, size: 20),
                              onPressed: () => _confirmDeleteProduct(context, p),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddEditProductDialog(BuildContext context, ProductModel? existing, String storeId) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Groceries');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imgCtrl = TextEditingController(text: existing?.image ?? '');
    final origPriceCtrl = TextEditingController(text: existing?.originalPrice.toStringAsFixed(0) ?? '100');
    final discPriceCtrl = TextEditingController(text: existing?.discountPrice?.toStringAsFixed(0) ?? '');
    final qtyCtrl = TextEditingController(text: existing?.availableQuantity.toString() ?? '20');
    final unitCtrl = TextEditingController(text: existing?.unit ?? '1 pc');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isEdit ? 'Edit Product' : 'Add Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Name *')),
              const SizedBox(height: 10),
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category *')),
              const SizedBox(height: 10),
              TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'Unit (e.g. 5kg, 1L, 1pc) *')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: origPriceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Original Price (₹) *'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: discPriceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Discount Price (₹)'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Available Stock Quantity *')),
              const SizedBox(height: 10),
              TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
              const SizedBox(height: 10),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;

              final orig = double.tryParse(origPriceCtrl.text.trim()) ?? 50.0;
              final disc = double.tryParse(discPriceCtrl.text.trim());
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 10;

              final productProvider = context.read<ProductProvider>();
              final product = ProductModel(
                id: existing?.id ?? 'prod_${DateTime.now().millisecondsSinceEpoch}',
                storeId: storeId,
                name: name,
                category: catCtrl.text.trim(),
                unit: unitCtrl.text.trim().isNotEmpty ? unitCtrl.text.trim() : '1 pc',
                originalPrice: orig,
                discountPrice: (disc != null && disc > 0 && disc < orig) ? disc : null,
                availableQuantity: qty,
                image: imgCtrl.text.trim().isNotEmpty
                    ? imgCtrl.text.trim()
                    : 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=500',
                description: descCtrl.text.trim(),
              );

              if (isEdit) {
                productProvider.updateProduct(product);
              } else {
                productProvider.addProduct(product);
              }

              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isEdit ? 'Product updated.' : 'Product added successfully.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteProduct(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Are you sure you want to delete ${product.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<ProductProvider>().deleteProduct(product.id);
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.closedRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
