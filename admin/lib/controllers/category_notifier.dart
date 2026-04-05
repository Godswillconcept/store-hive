import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/request.dart';

class CategoryNotifier with ChangeNotifier {
  List<Category> categoryList = [];
  bool isLoading = false;
  String? error;

  // Fetch categories from API
  Future<void> fetchCategories() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('categories');
      final data = response.data;

      if (data is Map && data['data'] != null) {
        categoryList = (data['data'] as List)
            .map((e) => Category.fromMap(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        categoryList = data
            .map((e) => Category.fromMap(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      error = 'Failed to load categories: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Refresh categories (alias for fetch)
  Future<void> refresh() => fetchCategories();

  // adding category
  addCategory(Category category) {
    categoryList.add(category);
    notifyListeners();
  }

  // loading category from the database into provider
  CategoryNotifier.all(List<Category> categories) {
    categoryList = categories;
    notifyListeners();
  }

  // delete category
  deleteCategory(Category category) {
    categoryList.remove(category);
    notifyListeners();
  }

  // Update category
  updateCategory(int id, Category updatedCategory) {
    final index = categoryList.indexWhere((c) => c.id == id);
    if (index != -1) {
      categoryList[index] = updatedCategory;
      notifyListeners();
    }
  }
}
