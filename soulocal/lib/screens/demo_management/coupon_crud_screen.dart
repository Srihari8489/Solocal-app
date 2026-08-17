import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/coupon_model.dart';
import '../../providers/coupon_provider.dart';

class CouponCrudScreen extends StatelessWidget {
  const CouponCrudScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final couponProvider = context.watch<CouponProvider>();
    final coupons = couponProvider.coupons;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Coupon Management', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditCouponDialog(context, null),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Coupon', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: coupons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final c = coupons[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.isActive ? AppColors.primaryLight : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.local_offer_rounded,
                    color: c.isActive ? AppColors.primary : Colors.grey,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            c.code,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.isActive ? AppColors.openGreenBg : AppColors.closedRedBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              c.isActive ? 'ACTIVE' : 'INACTIVE',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: c.isActive ? AppColors.openGreen : AppColors.closedRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        c.description.isNotEmpty
                            ? c.description
                            : (c.discountType == CouponType.flat
                                ? 'Flat ${Formatters.formatCurrency(c.discountValue)} OFF on min ${Formatters.formatCurrency(c.minOrderAmount)}'
                                : '${c.discountValue.toInt()}% OFF on min ${Formatters.formatCurrency(c.minOrderAmount)}'),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Min Order: ${Formatters.formatCurrency(c.minOrderAmount)}${c.maxDiscount != null ? ' • Max: ${Formatters.formatCurrency(c.maxDiscount!)}' : ''}',
                        style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                // Toggle active switch
                Switch(
                  value: c.isActive,
                  activeColor: AppColors.primary,
                  onChanged: (_) => couponProvider.toggleCouponActive(c.code),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.closedRed, size: 20),
                  onPressed: () => _confirmDeleteCoupon(context, c),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddEditCouponDialog(BuildContext context, CouponModel? existing) {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final valCtrl = TextEditingController(text: existing?.discountValue.toStringAsFixed(0) ?? '50');
    final minCtrl = TextEditingController(text: existing?.minOrderAmount.toStringAsFixed(0) ?? '300');
    final maxCtrl = TextEditingController(text: existing?.maxDiscount?.toStringAsFixed(0) ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    CouponType type = existing?.discountType ?? CouponType.flat;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(existing != null ? 'Edit Coupon' : 'Add Coupon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Coupon Code (e.g. FESTIVE20)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CouponType>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Discount Type'),
                  items: const [
                    DropdownMenuItem(value: CouponType.flat, child: Text('Flat Amount (₹)')),
                    DropdownMenuItem(value: CouponType.percentage, child: Text('Percentage (%)')),
                  ],
                  onChanged: (v) => setDialogState(() => type = v!),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: valCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: type == CouponType.flat ? 'Discount (₹)' : 'Discount (%)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: minCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Min Order (₹)'),
                      ),
                    ),
                  ],
                ),
                if (type == CouponType.percentage) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max Discount Cap (₹) (Optional)'),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description / Note'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final code = codeCtrl.text.trim().toUpperCase();
                if (code.isEmpty) return;

                final val = double.tryParse(valCtrl.text.trim()) ?? 50;
                final min = double.tryParse(minCtrl.text.trim()) ?? 300;
                final max = double.tryParse(maxCtrl.text.trim());

                final couponProvider = context.read<CouponProvider>();
                final newCoupon = CouponModel(
                  code: code,
                  discountType: type,
                  discountValue: val,
                  minOrderAmount: min,
                  maxDiscount: max,
                  description: descCtrl.text.trim().isNotEmpty
                      ? descCtrl.text.trim()
                      : '${type == CouponType.flat ? 'Flat ₹$val' : '$val%'} OFF on min ₹$min',
                  isActive: true,
                );

                couponProvider.addCoupon(newCoupon);
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Add Coupon'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteCoupon(BuildContext context, CouponModel coupon) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Coupon?'),
        content: Text('Are you sure you want to delete ${coupon.code}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<CouponProvider>().deleteCoupon(coupon.code);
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
