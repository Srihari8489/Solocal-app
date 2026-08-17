import 'cart_item_model.dart';

enum OrderStatus {
  orderPlaced,
  orderConfirmed,
  storePreparing,
  readyForDelivery,
  outForDelivery,
  delivered;

  String get displayName {
    switch (this) {
      case OrderStatus.orderPlaced:
        return 'Order Placed';
      case OrderStatus.orderConfirmed:
        return 'Order Confirmed';
      case OrderStatus.storePreparing:
        return 'Store Preparing';
      case OrderStatus.readyForDelivery:
        return 'Ready for Delivery';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }

  String get backendKey {
    switch (this) {
      case OrderStatus.orderPlaced:
        return 'ORDER_PLACED';
      case OrderStatus.orderConfirmed:
        return 'ORDER_CONFIRMED';
      case OrderStatus.storePreparing:
        return 'STORE_PREPARING';
      case OrderStatus.readyForDelivery:
        return 'READY_FOR_DELIVERY';
      case OrderStatus.outForDelivery:
        return 'OUT_FOR_DELIVERY';
      case OrderStatus.delivered:
        return 'DELIVERED';
    }
  }

  static OrderStatus fromString(String str) {
    final clean = str.toUpperCase().replaceAll(' ', '_');
    switch (clean) {
      case 'ORDER_PLACED':
      case 'PLACED':
        return OrderStatus.orderPlaced;
      case 'ORDER_CONFIRMED':
      case 'CONFIRMED':
        return OrderStatus.orderConfirmed;
      case 'STORE_PREPARING':
      case 'PREPARING':
        return OrderStatus.storePreparing;
      case 'READY_FOR_DELIVERY':
      case 'READY':
        return OrderStatus.readyForDelivery;
      case 'OUT_FOR_DELIVERY':
      case 'ON_THE_WAY':
        return OrderStatus.outForDelivery;
      case 'DELIVERED':
      case 'COMPLETED':
        return OrderStatus.delivered;
      default:
        return OrderStatus.orderPlaced;
    }
  }
}

class OrderStatusHistoryItem {
  final OrderStatus status;
  final DateTime timestamp;
  final String note;

  const OrderStatusHistoryItem({
    required this.status,
    required this.timestamp,
    this.note = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status.backendKey,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  factory OrderStatusHistoryItem.fromJson(Map<String, dynamic> json) {
    return OrderStatusHistoryItem(
      status: OrderStatus.fromString(json['status'] as String? ?? 'ORDER_PLACED'),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : (json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now()),
      note: json['note'] as String? ?? '',
    );
  }
}

class OrderModel {
  final String orderId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String landmark;
  final String deliveryInstructions;
  final String paymentMethod;
  final String storeId;
  final String storeName;
  final List<CartItemModel> items;
  final double subtotal;
  final double productDiscount;
  final String couponCode;
  final double couponDiscount;
  final double deliveryCharge;
  final double deliveryTip;
  final double finalTotal;
  final OrderStatus status;
  final List<OrderStatusHistoryItem> statusHistory;
  final DateTime createdAt;
  final String expectedDelivery;

  const OrderModel({
    required this.orderId,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    this.landmark = '',
    this.deliveryInstructions = '',
    required this.paymentMethod,
    required this.storeId,
    required this.storeName,
    required this.items,
    required this.subtotal,
    this.productDiscount = 0.0,
    this.couponCode = '',
    this.couponDiscount = 0.0,
    required this.deliveryCharge,
    this.deliveryTip = 0.0,
    required this.finalTotal,
    this.status = OrderStatus.orderPlaced,
    this.statusHistory = const [],
    required this.createdAt,
    this.expectedDelivery = '30-45 mins',
  });

  OrderModel copyWith({
    String? orderId,
    String? customerName,
    String? customerPhone,
    String? deliveryAddress,
    String? landmark,
    String? deliveryInstructions,
    String? paymentMethod,
    String? storeId,
    String? storeName,
    List<CartItemModel>? items,
    double? subtotal,
    double? productDiscount,
    String? couponCode,
    double? couponDiscount,
    double? deliveryCharge,
    double? deliveryTip,
    double? finalTotal,
    OrderStatus? status,
    List<OrderStatusHistoryItem>? statusHistory,
    DateTime? createdAt,
    String? expectedDelivery,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      landmark: landmark ?? this.landmark,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      storeId: storeId ?? this.storeId,
      storeName: storeName ?? this.storeName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      productDiscount: productDiscount ?? this.productDiscount,
      couponCode: couponCode ?? this.couponCode,
      couponDiscount: couponDiscount ?? this.couponDiscount,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      deliveryTip: deliveryTip ?? this.deliveryTip,
      finalTotal: finalTotal ?? this.finalTotal,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      createdAt: createdAt ?? this.createdAt,
      expectedDelivery: expectedDelivery ?? this.expectedDelivery,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'deliveryAddress': deliveryAddress,
      'landmark': landmark,
      'deliveryInstructions': deliveryInstructions,
      'paymentMethod': paymentMethod,
      'storeId': storeId,
      'storeName': storeName,
      'items': items.map((i) => i.toJson()).toList(),
      'subtotal': subtotal,
      'productDiscount': productDiscount,
      'couponCode': couponCode,
      'couponDiscount': couponDiscount,
      'deliveryCharge': deliveryCharge,
      'deliveryTip': deliveryTip,
      'finalTotal': finalTotal,
      'status': status.backendKey,
      'statusHistory': statusHistory.map((h) => h.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'expectedDelivery': expectedDelivery,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items = rawItems.map((i) => CartItemModel.fromJson(i as Map<String, dynamic>)).toList();

    final rawHistory = json['statusHistory'] as List<dynamic>? ?? json['history'] as List<dynamic>? ?? [];
    final history = rawHistory.map((h) => OrderStatusHistoryItem.fromJson(h as Map<String, dynamic>)).toList();

    return OrderModel(
      orderId: (json['orderId'] ?? json['order_id']) as String,
      customerName: (json['customerName'] ?? json['customer_name']) as String? ?? 'Customer',
      customerPhone: (json['customerPhone'] ?? json['customer_phone']) as String? ?? '',
      deliveryAddress: (json['deliveryAddress'] ?? json['delivery_address']) as String? ?? '',
      landmark: (json['landmark']) as String? ?? '',
      deliveryInstructions: (json['deliveryInstructions'] ?? json['delivery_instructions']) as String? ?? '',
      paymentMethod: (json['paymentMethod'] ?? json['payment_method']) as String? ?? 'Cash on Delivery',
      storeId: (json['storeId'] ?? json['store_id']) as String? ?? '',
      storeName: (json['storeName'] ?? json['store_name']) as String? ?? '',
      items: items,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      productDiscount: (json['productDiscount'] ?? json['product_discount'] as num?)?.toDouble() ?? 0.0,
      couponCode: (json['couponCode'] ?? json['coupon_code']) as String? ?? '',
      couponDiscount: (json['couponDiscount'] ?? json['coupon_discount'] as num?)?.toDouble() ?? 0.0,
      deliveryCharge: (json['deliveryCharge'] ?? json['delivery_charge'] as num?)?.toDouble() ?? 0.0,
      deliveryTip: (json['deliveryTip'] ?? json['delivery_tip'] as num?)?.toDouble() ?? 0.0,
      finalTotal: (json['finalTotal'] ?? json['final_total'] as num?)?.toDouble() ?? 0.0,
      status: OrderStatus.fromString(json['status'] as String? ?? 'ORDER_PLACED'),
      statusHistory: history,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : (json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now()),
      expectedDelivery: (json['expectedDelivery'] ?? json['expected_delivery']) as String? ?? '30-45 mins',
    );
  }
}
