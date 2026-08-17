import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../core/services/api_service.dart';
import '../core/services/notification_service.dart';
import '../core/utils/formatters.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];
  bool _isLoading = false;

  OrderProvider() {
    _seedInitialDemoOrder();
  }

  List<OrderModel> get orders => [..._orders];
  bool get isLoading => _isLoading;

  Future<void> refreshOrders() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
  }

  List<OrderModel> get activeOrders => _orders.where((o) => o.status != OrderStatus.delivered).toList();
  List<OrderModel> get completedOrders => _orders.where((o) => o.status == OrderStatus.delivered).toList();

  void _seedInitialDemoOrder() {
    // Initial demo order #SL10025 for instant interview demonstration
    final demoOrder = OrderModel(
      orderId: 'SL10025',
      customerName: 'Brie Larson',
      customerPhone: '+91 98765 43210',
      deliveryAddress: '33 York Road, RS Puram, Coimbatore',
      landmark: 'Near Flower Market',
      deliveryInstructions: 'Leave at front door',
      paymentMethod: 'Cash on Delivery',
      storeId: 'store_pazhamudir',
      storeName: 'Pazhamudir Store',
      items: [
        CartItemModel(
          product: const ProductModel(
            id: 'pazh_rice_5kg',
            storeId: 'store_pazhamudir',
            name: 'Rice 5kg',
            description: 'Premium quality aged aromatic ponni boiled rice.',
            image: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=500&auto=format&fit=crop&q=80',
            category: 'Groceries',
            originalPrice: 500.0,
            discountPrice: 450.0,
            availableQuantity: 20,
            unit: '5 kg',
          ),
          quantity: 1,
        ),
        CartItemModel(
          product: const ProductModel(
            id: 'pazh_apple',
            storeId: 'store_pazhamudir',
            name: 'Apple',
            description: 'Crunchy sweet and crisp Royal Gala apples.',
            image: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=500&auto=format&fit=crop&q=80',
            category: 'Fruits',
            originalPrice: 180.0,
            discountPrice: 160.0,
            availableQuantity: 25,
            unit: '1 kg',
          ),
          quantity: 1,
        ),
      ],
      subtotal: 610.0,
      productDiscount: 70.0,
      couponCode: 'SOLOCAL50',
      couponDiscount: 50.0,
      deliveryCharge: 30.0,
      deliveryTip: 10.0,
      finalTotal: 600.0,
      status: OrderStatus.storePreparing,
      statusHistory: [
        OrderStatusHistoryItem(
          status: OrderStatus.orderPlaced,
          timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
          note: 'Order placed by customer',
        ),
        OrderStatusHistoryItem(
          status: OrderStatus.orderConfirmed,
          timestamp: DateTime.now().subtract(const Duration(minutes: 18)),
          note: 'Order confirmed by store',
        ),
        OrderStatusHistoryItem(
          status: OrderStatus.storePreparing,
          timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
          note: 'Store is packing your fresh items',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      expectedDelivery: '30–45 mins',
    );

    _orders.add(demoOrder);
  }

  OrderModel? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((o) => o.orderId.toUpperCase() == orderId.toUpperCase());
    } catch (_) {
      return null;
    }
  }

  /// Create and place new order (Section 18 & 20)
  Future<OrderModel> placeOrder({
    required String customerName,
    required String customerPhone,
    required String deliveryAddress,
    String landmark = '',
    String deliveryInstructions = '',
    required String paymentMethod,
    required String storeId,
    required String storeName,
    required List<CartItemModel> items,
    required double subtotal,
    required double productDiscount,
    required String couponCode,
    required double couponDiscount,
    required double deliveryCharge,
    required double deliveryTip,
    required double finalTotal,
    required String expectedDelivery,
  }) async {
    final orderId = Formatters.generateOrderId();
    final now = DateTime.now();

    final newOrder = OrderModel(
      orderId: orderId,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      landmark: landmark,
      deliveryInstructions: deliveryInstructions,
      paymentMethod: paymentMethod,
      storeId: storeId,
      storeName: storeName,
      // Create snapshot copies of items
      items: items.map((i) => CartItemModel(product: i.product.copyWith(), quantity: i.quantity)).toList(),
      subtotal: subtotal,
      productDiscount: productDiscount,
      couponCode: couponCode,
      couponDiscount: couponDiscount,
      deliveryCharge: deliveryCharge,
      deliveryTip: deliveryTip,
      finalTotal: finalTotal,
      status: OrderStatus.orderPlaced,
      statusHistory: [
        OrderStatusHistoryItem(
          status: OrderStatus.orderPlaced,
          timestamp: now,
          note: 'Order placed by customer',
        ),
      ],
      createdAt: now,
      expectedDelivery: expectedDelivery,
    );

    _orders.insert(0, newOrder);
    notifyListeners();

    // Async sync with Node.js backend (which sends the single official FCM push notification)
    ApiService.createOrder(newOrder);

    return newOrder;
  }

  /// Update order status (Section 24 & 30)
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus, {String? note}) async {
    final index = _orders.indexWhere((o) => o.orderId.toUpperCase() == orderId.toUpperCase());
    if (index != -1) {
      final currentOrder = _orders[index];
      final newHistory = List<OrderStatusHistoryItem>.from(currentOrder.statusHistory);
      newHistory.add(OrderStatusHistoryItem(
        status: newStatus,
        timestamp: DateTime.now(),
        note: note ?? 'Status changed to ${newStatus.displayName}',
      ));

      _orders[index] = currentOrder.copyWith(
        status: newStatus,
        statusHistory: newHistory,
      );
      notifyListeners();

      // Sync with Node.js backend to push the single official FCM notification
      await ApiService.updateOrderStatus(orderId, newStatus, note: note);
    }
  }
}
