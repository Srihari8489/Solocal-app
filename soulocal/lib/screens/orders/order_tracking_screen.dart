import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../widgets/custom_image.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final order = orderProvider.getOrderById(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(
          child: Text('Order not found.'),
        ),
      );
    }

    final currentStageIndex = OrderStatus.values.indexOf(order.status);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order #${order.orderId}', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => orderProvider.refreshOrders(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Status Live Banner (Section 23)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.accent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          order.status.displayName.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Text(
                        'Est. Delivery: ${order.expectedDelivery}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _getStatusHeadline(order.status),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ordering from ${order.storeName}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Vertical Tracking Stepper (Section 23)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Lifecycle Tracking',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 6 Lifecycle Stages
                  ...List.generate(OrderStatus.values.length, (index) {
                    final stage = OrderStatus.values[index];
                    final isCompleted = index < currentStageIndex;
                    final isCurrent = index == currentStageIndex;
                    final isPending = index > currentStageIndex;
                    final isLast = index == OrderStatus.values.length - 1;

                    // Match timestamp from status history if exists
                    final historyItem = order.statusHistory.cast<OrderStatusHistoryItem?>().firstWhere(
                          (h) => h?.status == stage,
                          orElse: () => null,
                        );

                    return _buildTimelineStep(
                      stage: stage,
                      isCompleted: isCompleted,
                      isCurrent: isCurrent,
                      isPending: isPending,
                      isLast: isLast,
                      timestamp: historyItem?.timestamp,
                      note: historyItem?.note,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Ordered Items Snapshot Card (Section 44)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items in this Order',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${order.items.length} Items',
                        style: const TextStyle(fontSize: 12, color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.borderLight),
                  const SizedBox(height: 8),

                  ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        CustomImage(imageUrl: item.product.image, width: 44, height: 44, borderRadius: 10),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                '${item.quantity} × ${Formatters.formatCurrency(item.unitPrice)} (${item.product.unit})',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          Formatters.formatCurrency(item.totalItemPrice),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bill & Payment Summary Card (Section 23)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bill & Payment Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSummaryRow('Item Subtotal', Formatters.formatCurrency(order.subtotal)),
                  if (order.productDiscount > 0)
                    _buildSummaryRow('Product Discount', '-${Formatters.formatCurrency(order.productDiscount)}', isGreen: true),
                  if (order.couponDiscount > 0)
                    _buildSummaryRow('Coupon Discount (${order.couponCode})', '-${Formatters.formatCurrency(order.couponDiscount)}', isGreen: true),
                  _buildSummaryRow('Delivery Charge', Formatters.formatCurrency(order.deliveryCharge)),
                  if (order.deliveryTip > 0)
                    _buildSummaryRow('Delivery Tip', Formatters.formatCurrency(order.deliveryTip)),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: AppColors.borderLight),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(
                        Formatters.formatCurrency(order.finalTotal),
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.payment, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          'Payment Mode: ${order.paymentMethod}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Delivery Details Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Delivery Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.customerName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              order.deliveryAddress,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            if (order.landmark.isNotEmpty)
                              Text(
                                'Landmark: ${order.landmark}',
                                style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
                              ),
                            if (order.customerPhone.isNotEmpty)
                              Text(
                                'Phone: ${order.customerPhone}',
                                style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildTimelineStep({
    required OrderStatus stage,
    required bool isCompleted,
    required bool isCurrent,
    required bool isPending,
    required bool isLast,
    DateTime? timestamp,
    String? note,
  }) {
    Color indicatorColor;
    Widget indicatorChild;

    if (isCompleted) {
      indicatorColor = AppColors.openGreen;
      indicatorChild = const Icon(Icons.check, size: 14, color: Colors.white);
    } else if (isCurrent) {
      indicatorColor = AppColors.primary;
      indicatorChild = Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      );
    } else {
      indicatorColor = AppColors.border;
      indicatorChild = const SizedBox();
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Line & Circle Indicator
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  shape: BoxShape.circle,
                  border: isCurrent
                      ? Border.all(color: AppColors.primaryLight, width: 3)
                      : null,
                ),
                child: Center(child: indicatorChild),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.openGreen : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // Step Label & Subtitle
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        stage.displayName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isCurrent || isCompleted ? FontWeight.w700 : FontWeight.w500,
                          color: isCurrent
                              ? AppColors.primary
                              : (isCompleted ? AppColors.textPrimary : AppColors.textTertiary),
                        ),
                      ),
                      if (timestamp != null)
                        Text(
                          Formatters.formatTimeOnly(timestamp),
                          style: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getStageDescription(stage),
                    style: TextStyle(
                      fontSize: 12,
                      color: isCurrent ? AppColors.textSecondary : AppColors.textTertiary,
                    ),
                  ),
                  if (note != null && note.isNotEmpty && (isCurrent || isCompleted))
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        note,
                        style: const TextStyle(fontSize: 11, color: AppColors.openGreen, fontStyle: FontStyle.italic),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusHeadline(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return 'Your order has been placed!';
      case OrderStatus.orderConfirmed:
        return 'Store has confirmed your order.';
      case OrderStatus.storePreparing:
        return 'Store is preparing fresh items.';
      case OrderStatus.readyForDelivery:
        return 'Package packed & ready for pickup!';
      case OrderStatus.outForDelivery:
        return 'Delivery partner is on the way!';
      case OrderStatus.delivered:
        return 'Order delivered successfully!';
    }
  }

  String _getStageDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return 'Order details received and validated';
      case OrderStatus.orderConfirmed:
        return 'Store accepted and is verifying inventory';
      case OrderStatus.storePreparing:
        return 'Items are carefully packed and sealed';
      case OrderStatus.readyForDelivery:
        return 'Waiting for delivery partner assignment';
      case OrderStatus.outForDelivery:
        return 'Rider heading to your delivery address';
      case OrderStatus.delivered:
        return 'Package handed over safely at door';
    }
  }

  Widget _buildSummaryRow(String label, String value, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isGreen ? AppColors.openGreen : AppColors.textSecondary,
              fontWeight: isGreen ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isGreen ? AppColors.openGreen : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
