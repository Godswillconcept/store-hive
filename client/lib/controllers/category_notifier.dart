import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api/category_api_service.dart';

class CategoryNotifier with ChangeNotifier {
  List<Category> categoryList = [];
  bool isLoading = false;
  String? error;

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

  // Fetch parent categories from API
  Future<void> fetchParentCategories() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final response = await CategoryApiService.getParentCategories();

    if (response.success && response.data != null) {
      categoryList = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to fetch categories';
    }

    isLoading = false;
    notifyListeners();
  }

  // Fetch all categories from API
  Future<void> fetchAllCategories({String? search}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final response = await CategoryApiService.getAllCategories(search: search);

    if (response.success && response.data != null) {
      categoryList = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to fetch categories';
    }

    isLoading = false;
    notifyListeners();
  }
}
