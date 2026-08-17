enum CouponType { flat, percentage }

class CouponModel {
  final String code;
  final CouponType discountType;
  final double discountValue;
  final double minOrderAmount;
  final double? maxDiscount;
  final DateTime? expiryDate;
  final bool isActive;
  final String description;

  const CouponModel({
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    this.maxDiscount,
    this.expiryDate,
    this.isActive = true,
    this.description = '',
  });

  double calculateDiscount(double subtotal) {
    if (!isActive) return 0.0;
    if (subtotal < minOrderAmount) return 0.0;

    double calculated = 0.0;
    if (discountType == CouponType.flat) {
      calculated = discountValue;
    } else {
      calculated = (subtotal * discountValue) / 100.0;
      if (maxDiscount != null && calculated > maxDiscount!) {
        calculated = maxDiscount!;
      }
    }
    return calculated > subtotal ? subtotal : calculated;
  }

  CouponModel copyWith({
    String? code,
    CouponType? discountType,
    double? discountValue,
    double? minOrderAmount,
    double? maxDiscount,
    DateTime? expiryDate,
    bool? isActive,
    String? description,
  }) {
    return CouponModel(
      code: code ?? this.code,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'discountType': discountType.name,
      'discountValue': discountValue,
      'minOrderAmount': minOrderAmount,
      'maxDiscount': maxDiscount,
      'expiryDate': expiryDate?.toIso8601String(),
      'isActive': isActive,
      'description': description,
    };
  }

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      code: json['code'] as String,
      discountType: json['discountType'] == 'percentage' ? CouponType.percentage : CouponType.flat,
      discountValue: (json['discountValue'] as num).toDouble(),
      minOrderAmount: (json['minOrderAmount'] as num).toDouble(),
      maxDiscount: (json['maxDiscount'] as num?)?.toDouble(),
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : null,
      isActive: json['isActive'] as bool? ?? true,
      description: json['description'] as String? ?? '',
    );
  }
}
