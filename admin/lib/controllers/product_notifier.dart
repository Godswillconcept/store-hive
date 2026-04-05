import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/request.dart';

class ProductNotifier extends ChangeNotifier {
  List<Product> productList = [];
  bool isLoading = false;
  String? error;

  // Fetch products from API
  Future<void> fetchProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('products');
      final data = response.data;

      if (data is Map && data['data'] != null) {
        productList = (data['data'] as List)
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        productList = data
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      error = 'Failed to load products: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Fetch products by category
  Future<void> fetchProductsByCategory(int categoryId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('products', {'category_id': categoryId});
      final data = response.data;

      if (data is Map && data['data'] != null) {
        productList = (data['data'] as List)
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        productList = data
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      error = 'Failed to load products: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Refresh products
  Future<void> refresh() => fetchProducts();

  // adding product
  addProduct(Product product) {
    productList.add(product);
    notifyListeners();
  }

  // deleting product
  deleteProduct(Product product) {
    productList.remove(product);
    notifyListeners();
  }

  // loading product from the database into provider
  ProductNotifier.all(List<Product> products) {
    productList = products;
    notifyListeners();
  }

  // Update product
  updateProduct(int id, Product updatedProduct) {
    final index = productList.indexWhere((p) => p.id == id);
    if (index != -1) {
      productList[index] = updatedProduct;
      notifyListeners();
    }
  }
}
