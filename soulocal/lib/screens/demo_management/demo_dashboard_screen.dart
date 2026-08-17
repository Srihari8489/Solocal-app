import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'store_crud_screen.dart';
import 'category_crud_screen.dart';
import 'product_crud_screen.dart';
import 'coupon_crud_screen.dart';
import 'order_crud_screen.dart';

class DemoDashboardScreen extends StatelessWidget {
  const DemoDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Store & App Manager', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner Notice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.store_mall_directory_outlined, color: Colors.blue.shade800, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Merchant & Operations Console: Update store status, manage products and pricing, edit coupons, and advance order deliveries in real-time.',
                    style: TextStyle(
                      color: Colors.blue.shade900,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Order Status Manager
          _buildManagementCard(
            context,
            icon: Icons.local_shipping_outlined,
            title: 'Order Dispatch & Status Manager',
            subtitle: 'Advance order stages (Placed ➔ Confirmed ➔ Preparing ➔ Ready ➔ Out for Delivery ➔ Delivered) & dispatch status updates',
            color: AppColors.primary,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrderCrudScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          // Store Management
          _buildManagementCard(
            context,
            icon: Icons.storefront_outlined,
            title: 'Store Management',
            subtitle: 'Add, edit, delete stores, search, and toggle Open/Closed status in real-time',
            color: const Color(0xFF2E7D32),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StoreCrudScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          // Product Management
          _buildManagementCard(
            context,
            icon: Icons.inventory_2_outlined,
            title: 'Product Management',
            subtitle: 'Select store, manage products, discount pricing, and live inventory stock count',
            color: const Color(0xFF1565C0),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProductCrudScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          // Category Management
          _buildManagementCard(
            context,
            icon: Icons.category_outlined,
            title: 'Category Management',
            subtitle: 'Add, edit, and delete store & product categories',
            color: const Color(0xFF6A1B9A),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CategoryCrudScreen()),
              );
            },
          ),
          const SizedBox(height: 14),

          // Coupon Management
          _buildManagementCard(
            context,
            icon: Icons.local_offer_outlined,
            title: 'Coupon Management',
            subtitle: 'Add, edit, delete, and activate/deactivate discount coupons (SOLOCAL50, WELCOME10)',
            color: const Color(0xFFC2185B),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CouponCrudScreen()),
              );
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildManagementCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
