class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final bool isStoreCategory;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    this.isStoreCategory = false,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    String? icon,
    bool? isStoreCategory,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      isStoreCategory: isStoreCategory ?? this.isStoreCategory,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'isStoreCategory': isStoreCategory,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '🛒',
      isStoreCategory: json['isStoreCategory'] as bool? ?? false,
    );
  }
}
