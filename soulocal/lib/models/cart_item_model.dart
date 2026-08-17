import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  int quantity;

  CartItemModel({
    required this.product,
    this.quantity = 1,
  });

  String get storeId => product.storeId;

  double get unitPrice => product.currentPrice;

  double get originalUnitPrice => product.originalPrice;

  double get totalItemPrice => unitPrice * quantity;

  double get totalOriginalPrice => originalUnitPrice * quantity;

  double get totalSavings => (originalUnitPrice - unitPrice) * quantity;

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int? ?? 1,
    );
  }
}
