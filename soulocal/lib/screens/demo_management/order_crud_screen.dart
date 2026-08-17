import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../orders/order_tracking_screen.dart';

class OrderCrudScreen extends StatefulWidget {
  const OrderCrudScreen({super.key});

  @override
  State<OrderCrudScreen> createState() => _OrderCrudScreenState();
}

class _OrderCrudScreenState extends State<OrderCrudScreen> {
  String? _selectedOrderId;
  OrderStatus _targetStatus = OrderStatus.storePreparing;
  final TextEditingController _noteController = TextEditingController();
  bool _isUpdating = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final orders = orderProvider.orders;

    if (orders.isNotEmpty && _selectedOrderId == null) {
      _selectedOrderId = orders.first.orderId;
      _targetStatus = orders.first.status;
    }

    final selectedOrder = _selectedOrderId != null ? orderProvider.getOrderById(_selectedOrderId!) : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Order Status & FCM Push', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instructions banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.bolt, color: AppColors.primary, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Select an order below and change its status. When you click "Update Status & Push FCM", the backend receives the change and dispatches an FCM push notification.',
                      style: TextStyle(fontSize: 12, color: AppColors.primaryDark, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Order Selector Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Order to Manage', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 10),
                  if (orders.isEmpty)
                    const Text('No orders found. Place an order from the app first.')
                  else
                    DropdownButtonFormField<String>(
                      value: _selectedOrderId,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      items: orders.map((o) {
                        return DropdownMenuItem(
                          value: o.orderId,
                          child: Text('#${o.orderId} • ${o.storeName} (${Formatters.formatCurrency(o.finalTotal)})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedOrderId = val;
                            final o = orderProvider.getOrderById(val);
                            if (o != null) _targetStatus = o.status;
                          });
                        }
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Selected Order Overview & Status Transition Card (Section 24)
            if (selectedOrder != null) ...[
              Container(
                padding: const EdgeInsets.all(18),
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
                        Text(
                          'Order #${selectedOrder.orderId}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        _buildStatusBadge(selectedOrder.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Store: ${selectedOrder.storeName} | Customer: ${selectedOrder.customerName}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    Text(
                      'Items: ${selectedOrder.items.map((i) => '${i.quantity}x ${i.product.name}').join(', ')}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const Divider(height: 20, color: AppColors.borderLight),

                    // New Status Selector Dropdown
                    const Text('Change Target Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<OrderStatus>(
                      value: _targetStatus,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      items: OrderStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Row(
                            children: [
                              _buildStatusIndicatorDot(status),
                              const SizedBox(width: 8),
                              Text(status.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _targetStatus = val);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Custom Note
                    TextField(
                      controller: _noteController,
                      decoration: InputDecoration(
                        labelText: 'Optional Update Note / Reason',
                        hintText: 'e.g. Package ready for delivery partner',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // FCM Message Preview
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.notifications_active_outlined, color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('FCM Notification Payload Body:', style: TextStyle(fontSize: 10, color: AppColors.textTertiary)),
                                Text(
                                  _getFCMMessagePreview(_targetStatus, selectedOrder.orderId),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isUpdating ? null : () => _handleUpdateStatus(context, selectedOrder.orderId),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              child: _isUpdating
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Update Status & Push FCM', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // View Tracking Screen Shortcut
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => OrderTrackingScreen(orderId: selectedOrder.orderId),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.location_searching, size: 16, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text('View Live Stepper Tracking', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.displayName,
        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  Widget _buildStatusIndicatorDot(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.orderPlaced:
        color = Colors.blue;
        break;
      case OrderStatus.orderConfirmed:
        color = Colors.purple;
        break;
      case OrderStatus.storePreparing:
        color = AppColors.primary;
        break;
      case OrderStatus.readyForDelivery:
        color = Colors.teal;
        break;
      case OrderStatus.outForDelivery:
        color = Colors.orange;
        break;
      case OrderStatus.delivered:
        color = AppColors.openGreen;
        break;
    }
    return Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }

  String _getFCMMessagePreview(OrderStatus status, String orderId) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return 'Your order #$orderId has been placed successfully.';
      case OrderStatus.orderConfirmed:
        return 'Your order has been confirmed by the store.';
      case OrderStatus.storePreparing:
        return 'Your order is being prepared.';
      case OrderStatus.readyForDelivery:
        return 'Your order is ready for delivery.';
      case OrderStatus.outForDelivery:
        return 'Your order is on the way.';
      case OrderStatus.delivered:
        return 'Your order has been delivered successfully.';
    }
  }

  Future<void> _handleUpdateStatus(BuildContext context, String orderId) async {
    final messenger = ScaffoldMessenger.of(context);
    final orderProvider = context.read<OrderProvider>();
    final note = _noteController.text.trim();

    setState(() => _isUpdating = true);
    try {
      await orderProvider.updateOrderStatus(
        orderId,
        _targetStatus,
        note: note.isNotEmpty ? note : null,
      );

      _noteController.clear();

      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text('Order #$orderId status updated to ${_targetStatus.displayName}. FCM dispatched!'),
          backgroundColor: AppColors.openGreen,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }
}
