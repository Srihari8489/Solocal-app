import 'package:flutter/foundation.dart';
import '../models/coupon_model.dart';
import '../core/data/mock_data.dart';

class CouponProvider extends ChangeNotifier {
  List<CouponModel> _coupons = [];

  CouponProvider() {
    _coupons = MockData.initialCoupons;
  }

  List<CouponModel> get coupons => [..._coupons];

  List<CouponModel> get activeCoupons => _coupons.where((c) => c.isActive).toList();

  CouponModel? findCoupon(String code) {
    try {
      return _coupons.firstWhere((c) => c.code.toUpperCase() == code.trim().toUpperCase());
    } catch (_) {
      return null;
    }
  }

  // --- CRUD Operations (Demo Management Flow) ---

  void addCoupon(CouponModel newCoupon) {
    _coupons.add(newCoupon);
    notifyListeners();
  }

  void updateCoupon(CouponModel updatedCoupon) {
    final index = _coupons.indexWhere((c) => c.code.toUpperCase() == updatedCoupon.code.toUpperCase());
    if (index != -1) {
      _coupons[index] = updatedCoupon;
      notifyListeners();
    }
  }

  void deleteCoupon(String code) {
    _coupons.removeWhere((c) => c.code.toUpperCase() == code.toUpperCase());
    notifyListeners();
  }

  void toggleCouponActive(String code) {
    final index = _coupons.indexWhere((c) => c.code.toUpperCase() == code.toUpperCase());
    if (index != -1) {
      final current = _coupons[index];
      _coupons[index] = current.copyWith(isActive: !current.isActive);
      notifyListeners();
    }
  }
}
