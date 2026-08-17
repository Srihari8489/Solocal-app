import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/coupon_model.dart';
import '../models/store_model.dart';

enum AddToCartResult {
  added,
  storeConflict,
  outOfStock,
  quantityExceeded,
}

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  StoreModel? _currentStore;
  CouponModel? _appliedCoupon;
  double _deliveryTip = 0.0;

  List<CartItemModel> get items => [..._items];
  StoreModel? get currentStore => _currentStore;
  CouponModel? get appliedCoupon => _appliedCoupon;
  double get deliveryTip => _deliveryTip;

  bool get isEmpty => _items.isEmpty;
  int get totalItemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  // --- Dynamic Calculations (Section 11 & 39) ---

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalItemPrice);

  double get originalSubtotal => _items.fold(0.0, (sum, item) => sum + item.totalOriginalPrice);

  double get productDiscount => (originalSubtotal - subtotal).clamp(0.0, double.infinity);

  double get couponDiscount {
    if (_appliedCoupon == null) return 0.0;
    return _appliedCoupon!.calculateDiscount(subtotal);
  }

  double get deliveryCharge => _items.isNotEmpty && _currentStore != null ? _currentStore!.deliveryCharge : 0.0;

  double get finalTotal {
    if (_items.isEmpty) return 0.0;
    final total = subtotal - couponDiscount + deliveryCharge + _deliveryTip;
    return total < 0 ? 0.0 : total;
  }

  bool get isMinOrderSatisfied {
    if (_currentStore == null || _items.isEmpty) return true;
    return subtotal >= _currentStore!.minOrderAmount;
  }

  double get minOrderDeficit {
    if (_currentStore == null || _items.isEmpty) return 0.0;
    final deficit = _currentStore!.minOrderAmount - subtotal;
    return deficit > 0 ? deficit : 0.0;
  }

  // --- Cart Actions ---

  /// Add product to cart with store conflict detection (Section 12)
  AddToCartResult addToCart(ProductModel product, StoreModel store, {int quantity = 1, bool forceClear = false}) {
    if (product.isOutOfStock) {
      return AddToCartResult.outOfStock;
    }

    if (_items.isNotEmpty && _currentStore != null && _currentStore!.id != store.id) {
      if (!forceClear) {
        return AddToCartResult.storeConflict;
      } else {
        clearCart();
      }
    }

    _currentStore = store;
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex != -1) {
      final newQty = _items[existingIndex].quantity + quantity;
      if (newQty > product.availableQuantity) {
        return AddToCartResult.quantityExceeded;
      }
      _items[existingIndex].quantity = newQty;
    } else {
      if (quantity > product.availableQuantity) {
        return AddToCartResult.quantityExceeded;
      }
      _items.add(CartItemModel(product: product, quantity: quantity));
    }

    // Re-verify coupon validity if subtotal changed
    _revalidateCoupon();
    notifyListeners();
    return AddToCartResult.added;
  }

  int getProductQuantityInCart(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      return _items[index].quantity;
    }
    return 0;
  }

  void updateQuantity(String productId, int newQuantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (newQuantity <= 0) {
        _items.removeAt(index);
        if (_items.isEmpty) {
          _currentStore = null;
          _appliedCoupon = null;
          _deliveryTip = 0.0;
        }
      } else {
        final available = _items[index].product.availableQuantity;
        _items[index].quantity = newQuantity > available ? available : newQuantity;
      }
      _revalidateCoupon();
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    if (_items.isEmpty) {
      _currentStore = null;
      _appliedCoupon = null;
      _deliveryTip = 0.0;
    } else {
      _revalidateCoupon();
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _currentStore = null;
    _appliedCoupon = null;
    _deliveryTip = 0.0;
    notifyListeners();
  }

  // --- Coupon Logic (Section 14) ---

  String? applyCoupon(CouponModel coupon) {
    if (!coupon.isActive) {
      return 'Coupon is no longer active.';
    }
    if (subtotal < coupon.minOrderAmount) {
      return 'Add items worth ₹${(coupon.minOrderAmount - subtotal).toStringAsFixed(0)} more to use this coupon.';
    }
    _appliedCoupon = coupon;
    notifyListeners();
    return null; // Success
  }

  void removeCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }

  void _revalidateCoupon() {
    if (_appliedCoupon != null) {
      if (subtotal < _appliedCoupon!.minOrderAmount) {
        _appliedCoupon = null;
      }
    }
  }

  // --- Delivery Tip (Section 15) ---

  void setDeliveryTip(double tip) {
    _deliveryTip = tip;
    notifyListeners();
  }
}
