import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../core/data/mock_data.dart';

class CategoryProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  String _selectedCategoryId = 'cat_all';

  CategoryProvider() {
    _categories = MockData.initialCategories;
  }

  List<CategoryModel> get categories => [..._categories];

  List<CategoryModel> get productCategories =>
      _categories.where((c) => c.id != 'cat_all').toList();

  String get selectedCategoryId => _selectedCategoryId;

  CategoryModel get selectedCategory =>
      _categories.firstWhere((c) => c.id == _selectedCategoryId,
          orElse: () => _categories.first);

  void selectCategory(String id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  // --- CRUD Operations (Demo Management Flow) ---

  void addCategory(CategoryModel newCategory) {
    _categories.add(newCategory);
    notifyListeners();
  }

  void updateCategory(CategoryModel updatedCategory) {
    final index = _categories.indexWhere((c) => c.id == updatedCategory.id);
    if (index != -1) {
      _categories[index] = updatedCategory;
      notifyListeners();
    }
  }

  void deleteCategory(String categoryId) {
    _categories.removeWhere((c) => c.id == categoryId);
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = 'cat_all';
    }
    notifyListeners();
  }
}
