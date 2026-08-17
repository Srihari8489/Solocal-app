import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/store_model.dart';
import '../../providers/store_provider.dart';
import '../../widgets/custom_image.dart';

class StoreCrudScreen extends StatefulWidget {
  const StoreCrudScreen({super.key});

  @override
  State<StoreCrudScreen> createState() => _StoreCrudScreenState();
}

class _StoreCrudScreenState extends State<StoreCrudScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storeProvider = context.watch<StoreProvider>();
    final stores = storeProvider.filteredStores;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Store Management', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditStoreDialog(context, null),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Store', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search & Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => storeProvider.setSearchQuery(v),
              decoration: InputDecoration(
                hintText: 'Search stores...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          storeProvider.setSearchQuery('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // Stores List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
              itemCount: stores.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final store = stores[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      CustomImage(imageUrl: store.image, width: 56, height: 56, borderRadius: 12),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    store.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${store.category} • Min: ${Formatters.formatCurrency(store.minOrderAmount)} • Fee: ${Formatters.formatCurrency(store.deliveryCharge)}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                // Toggle Open/Closed
                                InkWell(
                                  onTap: () => storeProvider.toggleStoreOpenStatus(store.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: store.isOpen ? AppColors.openGreenBg : AppColors.closedRedBg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: store.isOpen ? AppColors.openGreen : AppColors.closedRed,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          store.isOpen ? 'Open (Toggle)' : 'Closed (Toggle)',
                                          style: TextStyle(
                                            color: store.isOpen ? AppColors.openGreen : AppColors.closedRed,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Edit and Delete Icons
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
                        onPressed: () => _showAddEditStoreDialog(context, store),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.closedRed, size: 20),
                        onPressed: () => _confirmDeleteStore(context, store),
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

  void _showAddEditStoreDialog(BuildContext context, StoreModel? existing) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Groceries');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imgCtrl = TextEditingController(text: existing?.image ?? '');
    final minCtrl = TextEditingController(text: existing?.minOrderAmount.toStringAsFixed(0) ?? '100');
    final timeCtrl = TextEditingController(text: existing?.deliveryTime ?? '30–45 mins');
    final feeCtrl = TextEditingController(text: existing?.deliveryCharge.toStringAsFixed(0) ?? '30');
    bool isOpen = existing?.isOpen ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEdit ? 'Edit Store' : 'Add New Store'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Store Name')),
                const SizedBox(height: 10),
                TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
                const SizedBox(height: 10),
                TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Order (₹)'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: feeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Delivery (₹)'))),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Delivery Time')),
                const SizedBox(height: 10),
                SwitchListTile(
                  title: const Text('Store Status', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: Text(isOpen ? 'Currently Open' : 'Currently Closed', style: TextStyle(fontSize: 11, color: isOpen ? AppColors.openGreen : AppColors.closedRed)),
                  value: isOpen,
                  activeColor: AppColors.openGreen,
                  onChanged: (v) => setDialogState(() => isOpen = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                final storeProvider = context.read<StoreProvider>();
                final store = StoreModel(
                  id: existing?.id ?? 'store_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  category: catCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  image: imgCtrl.text.trim().isNotEmpty
                      ? imgCtrl.text.trim()
                      : 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=500',
                  minOrderAmount: double.tryParse(minCtrl.text.trim()) ?? 100,
                  deliveryTime: timeCtrl.text.trim(),
                  deliveryCharge: double.tryParse(feeCtrl.text.trim()) ?? 30,
                  isOpen: isOpen,
                );

                if (isEdit) {
                  storeProvider.updateStore(store);
                } else {
                  storeProvider.addStore(store);
                }

                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isEdit ? 'Store updated.' : 'Store added successfully.')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isEdit ? 'Save Changes' : 'Create Store'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteStore(BuildContext context, StoreModel store) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Store?'),
        content: Text('Are you sure you want to delete ${store.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<StoreProvider>().deleteStore(store.id);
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
