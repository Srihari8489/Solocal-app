import 'package:flutter_test/flutter_test.dart';
import 'package:soulocal/models/product_model.dart';
import 'package:soulocal/models/store_model.dart';
import 'package:soulocal/models/coupon_model.dart';
import 'package:soulocal/models/order_model.dart';
import 'package:soulocal/providers/cart_provider.dart';

void main() {
  group('CartProvider Calculations & Rules Tests', () {
    late CartProvider cart;
    late StoreModel storeA;
    late StoreModel storeB;
    late ProductModel product1;
    late ProductModel product2;

    setUp(() {
      cart = CartProvider();

      storeA = const StoreModel(
        id: 'store_a',
        name: 'Store A',
        image: '',
        category: 'Groceries',
        description: '',
        isOpen: true,
        minOrderAmount: 200.0,
        deliveryTime: '30 mins',
        deliveryCharge: 30.0,
      );

      storeB = const StoreModel(
        id: 'store_b',
        name: 'Store B',
        image: '',
        category: 'Dairy',
        description: '',
        isOpen: true,
        minOrderAmount: 50.0,
        deliveryTime: '15 mins',
        deliveryCharge: 20.0,
      );

      product1 = const ProductModel(
        id: 'p1',
        storeId: 'store_a',
        name: 'Rice 5kg',
        description: '',
        image: '',
        category: 'Groceries',
        originalPrice: 500.0,
        discountPrice: 450.0,
        availableQuantity: 10,
      );

      product2 = const ProductModel(
        id: 'p2',
        storeId: 'store_a',
        name: 'Biscuits',
        description: '',
        image: '',
        category: 'Snacks',
        originalPrice: 40.0,
        discountPrice: 30.0,
        availableQuantity: 20,
      );
    });

    test('Adding product calculates subtotal, discounts and final payable amount', () {
      final res = cart.addToCart(product1, storeA, quantity: 1);
      expect(res, AddToCartResult.added);
      expect(cart.subtotal, 450.0);
      expect(cart.productDiscount, 50.0);
      expect(cart.deliveryCharge, 30.0);
      expect(cart.finalTotal, 480.0); // 450 + 30
      expect(cart.isMinOrderSatisfied, true);
    });

    test('Applying coupon SOLOCAL50 correctly discounts final payable amount', () {
      cart.addToCart(product1, storeA, quantity: 1); // 450

      const coupon = CouponModel(
        code: 'SOLOCAL50',
        discountType: CouponType.flat,
        discountValue: 50.0,
        minOrderAmount: 300.0,
      );

      final error = cart.applyCoupon(coupon);
      expect(error, isNull);
      expect(cart.couponDiscount, 50.0);
      expect(cart.finalTotal, 430.0); // 450 - 50 + 30
    });

    test('Adding tip updates final amount dynamically', () {
      cart.addToCart(product1, storeA, quantity: 1); // 450 + 30 = 480
      cart.setDeliveryTip(20.0);
      expect(cart.deliveryTip, 20.0);
      expect(cart.finalTotal, 500.0); // 480 + 20
    });

    test('Minimum order validation checks subtotal threshold', () {
      cart.addToCart(product2, storeA, quantity: 1); // 30 (Min order is 200)
      expect(cart.subtotal, 30.0);
      expect(cart.isMinOrderSatisfied, false);
      expect(cart.minOrderDeficit, 170.0);
    });

    test('Store conflict is triggered when adding item from different store', () {
      cart.addToCart(product1, storeA, quantity: 1);
      final productB = const ProductModel(
        id: 'pB',
        storeId: 'store_b',
        name: 'Milk 1L',
        description: '',
        image: '',
        category: 'Dairy',
        originalPrice: 60.0,
        availableQuantity: 10,
      );

      final result = cart.addToCart(productB, storeB, quantity: 1);
      expect(result, AddToCartResult.storeConflict);

      // Force clear adds item and updates store
      final forcedResult = cart.addToCart(productB, storeB, quantity: 1, forceClear: true);
      expect(forcedResult, AddToCartResult.added);
      expect(cart.currentStore?.id, 'store_b');
      expect(cart.items.length, 1);
    });
  });

  group('OrderStatus Lifecycle Tests', () {
    test('All 6 stages transition accurately', () {
      expect(OrderStatus.values.length, 6);
      expect(OrderStatus.orderPlaced.displayName, 'Order Placed');
      expect(OrderStatus.orderConfirmed.displayName, 'Order Confirmed');
      expect(OrderStatus.storePreparing.displayName, 'Store Preparing');
      expect(OrderStatus.readyForDelivery.displayName, 'Ready for Delivery');
      expect(OrderStatus.outForDelivery.displayName, 'Out for Delivery');
      expect(OrderStatus.delivered.displayName, 'Delivered');
    });
  });
}
