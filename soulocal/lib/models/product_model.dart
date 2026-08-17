class ProductModel {
  final String id;
  final String storeId;
  final String name;
  final String description;
  final String image;
  final String category;
  final double originalPrice;
  final double? discountPrice;
  final int availableQuantity;
  final String unit;
  final double rating;

  const ProductModel({
    required this.id,
    required this.storeId,
    required this.name,
    required this.description,
    required this.image,
    required this.category,
    required this.originalPrice,
    this.discountPrice,
    required this.availableQuantity,
    this.unit = '1 pc',
    this.rating = 4.6,
  });

  double get currentPrice => discountPrice ?? originalPrice;

  bool get hasDiscount => discountPrice != null && discountPrice! < originalPrice;

  double get discountAmount => hasDiscount ? (originalPrice - discountPrice!) : 0.0;

  int get discountPercentage => hasDiscount ? (((originalPrice - discountPrice!) / originalPrice) * 100).round() : 0;

  bool get isOutOfStock => availableQuantity <= 0;

  ProductModel copyWith({
    String? id,
    String? storeId,
    String? name,
    String? description,
    String? image,
    String? category,
    double? originalPrice,
    double? discountPrice,
    int? availableQuantity,
    String? unit,
    double? rating,
  }) {
    return ProductModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      description: description ?? this.description,
      image: image ?? this.image,
      category: category ?? this.category,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPrice: discountPrice ?? this.discountPrice,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      unit: unit ?? this.unit,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'storeId': storeId,
      'name': name,
      'description': description,
      'image': image,
      'category': category,
      'originalPrice': originalPrice,
      'discountPrice': discountPrice,
      'availableQuantity': availableQuantity,
      'unit': unit,
      'rating': rating,
    };
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      storeId: json['storeId'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      image: json['image'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      originalPrice: (json['originalPrice'] as num).toDouble(),
      discountPrice: (json['discountPrice'] as num?)?.toDouble(),
      availableQuantity: (json['availableQuantity'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String? ?? '1 pc',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
    );
  }
}
