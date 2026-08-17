class StoreModel {
  final String id;
  final String name;
  final String image;
  final String category;
  final String description;
  final bool isOpen;
  final double minOrderAmount;
  final String deliveryTime;
  final double deliveryCharge;
  final double rating;
  final String distance;

  const StoreModel({
    required this.id,
    required this.name,
    required this.image,
    required this.category,
    required this.description,
    required this.isOpen,
    required this.minOrderAmount,
    required this.deliveryTime,
    required this.deliveryCharge,
    this.rating = 4.5,
    this.distance = '1.2 km',
  });

  StoreModel copyWith({
    String? id,
    String? name,
    String? image,
    String? category,
    String? description,
    bool? isOpen,
    double? minOrderAmount,
    String? deliveryTime,
    double? deliveryCharge,
    double? rating,
    String? distance,
  }) {
    return StoreModel(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      category: category ?? this.category,
      description: description ?? this.description,
      isOpen: isOpen ?? this.isOpen,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      rating: rating ?? this.rating,
      distance: distance ?? this.distance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'category': category,
      'description': description,
      'isOpen': isOpen,
      'minOrderAmount': minOrderAmount,
      'deliveryTime': deliveryTime,
      'deliveryCharge': deliveryCharge,
      'rating': rating,
      'distance': distance,
    };
  }

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] as String,
      name: json['name'] as String,
      image: json['image'] as String,
      category: json['category'] as String,
      description: json['description'] as String? ?? '',
      isOpen: json['isOpen'] as bool? ?? true,
      minOrderAmount: (json['minOrderAmount'] as num).toDouble(),
      deliveryTime: json['deliveryTime'] as String? ?? '30-45 mins',
      deliveryCharge: (json['deliveryCharge'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      distance: json['distance'] as String? ?? '1.2 km',
    );
  }
}
