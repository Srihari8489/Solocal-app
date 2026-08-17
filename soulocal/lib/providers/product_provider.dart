import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../core/data/mock_data.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  String _searchQuery = '';
  bool _isLoading = false;

  ProductProvider() {
    _products = MockData.initialProducts;
  }

  List<ProductModel> get allProducts => [..._products];
  bool get isLoading => _isLoading;

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
  }

  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<ProductModel> getProductsForStore(String storeId, {String? category}) {
    return _products.where((p) {
      final matchesStore = p.storeId == storeId;
      final matchesCategory = category == null ||
          category == 'All' ||
          p.category.toLowerCase() == category.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesStore && matchesCategory && matchesSearch;
    }).toList();
  }

  List<ProductModel> getProductsByCategory(String categoryName) {
    if (categoryName.toLowerCase() == 'all') {
      return _products;
    }
    return _products.where((p) => p.category.toLowerCase() == categoryName.toLowerCase()).toList();
  }

  ProductModel? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void updateStock(String productId, int quantityDeduction) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final current = _products[index];
      final newQty = (current.availableQuantity - quantityDeduction).clamp(0, 9999);
      _products[index] = current.copyWith(availableQuantity: newQty);
      notifyListeners();
    }
  }

  // --- CRUD Operations (Demo Management Flow) ---

  void addProduct(ProductModel newProduct) {
    _products.add(newProduct);
    notifyListeners();
  }

  void updateProduct(ProductModel updatedProduct) {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      notifyListeners();
    }
  }

  void deleteProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  void updateAvailableQuantity(String productId, int newQuantity) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index] = _products[index].copyWith(availableQuantity: newQuantity);
      notifyListeners();
    }
  }
}
