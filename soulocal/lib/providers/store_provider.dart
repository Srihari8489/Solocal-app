import 'package:flutter/foundation.dart';
import '../models/store_model.dart';
import '../core/data/mock_data.dart';

class StoreProvider extends ChangeNotifier {
  List<StoreModel> _stores = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;

  StoreProvider() {
    _stores = MockData.initialStores;
  }

  List<StoreModel> get stores => [..._stores];
  bool get isLoading => _isLoading;

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
  }

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<StoreModel> get filteredStores {
    return _stores.where((store) {
      final matchesSearch = _searchQuery.isEmpty ||
          store.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          store.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          store.description.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == 'All' ||
          store.category.toLowerCase() == _selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  StoreModel? getStoreById(String id) {
    try {
      return _stores.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // --- CRUD Operations (Demo Management Flow) ---

  void addStore(StoreModel newStore) {
    _stores.add(newStore);
    notifyListeners();
  }

  void updateStore(StoreModel updatedStore) {
    final index = _stores.indexWhere((s) => s.id == updatedStore.id);
    if (index != -1) {
      _stores[index] = updatedStore;
      notifyListeners();
    }
  }

  void deleteStore(String storeId) {
    _stores.removeWhere((s) => s.id == storeId);
    notifyListeners();
  }

  void toggleStoreOpenStatus(String storeId) {
    final index = _stores.indexWhere((s) => s.id == storeId);
    if (index != -1) {
      final current = _stores[index];
      _stores[index] = current.copyWith(isOpen: !current.isOpen);
      notifyListeners();
    }
  }
}
