import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../services/api/product_api_service.dart';
import '../services/api/review_api_service.dart';

class ProductNotifier with ChangeNotifier {
  List<Product> productList = [];
  bool isLoading = false;
  String? error;

  // Reviews storage - key is productId
  Map<int, List<Review>> _productReviews = {};

  // Loading states for reviews
  Map<int, bool> _loadingReviews = {};
  Map<int, String?> _reviewErrors = {};

  // adding product
  addProduct(Product product) {
    productList.add(product);
    notifyListeners();
  }

  // loading product from the database into provider
  ProductNotifier.all(List<Product> products) {
    productList = products;
    notifyListeners();
  }

  // delete product
  deleteProduct(Product product) {
    productList.remove(product);
    notifyListeners();
  }

  // Fetch products from API
  Future<void> fetchProducts({int? categoryId, String? search}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final response = await ProductApiService.getProducts(
      categoryId: categoryId,
      search: search,
    );

    if (response.success && response.data != null) {
      productList = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to fetch products';
    }

    isLoading = false;
    notifyListeners();
  }

  // Fetch latest products
  Future<void> fetchLatestProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final response = await ProductApiService.getLatestProducts();

    if (response.success && response.data != null) {
      productList = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to fetch latest products';
    }

    isLoading = false;
    notifyListeners();
  }

  // Fetch top deals
  Future<void> fetchTopDeals() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final response = await ProductApiService.getTopDeals();

    if (response.success && response.data != null) {
      productList = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to fetch top deals';
    }

    isLoading = false;
    notifyListeners();
  }

  // Get reviews for a product
  List<Review> getProductReviews(int productId) {
    return _productReviews[productId] ?? [];
  }

  // Get average rating for a product
  double getAverageRating(int productId) {
    final reviews = getProductReviews(productId);
    if (reviews.isEmpty) return 0.0;

    final totalRating = reviews.fold<double>(0, (sum, r) => sum + r.rating);
    return totalRating / reviews.length;
  }

  // Check if reviews are loading for a product
  bool isLoadingReviews(int productId) {
    return _loadingReviews[productId] ?? false;
  }

  // Get review error for a product
  String? getReviewError(int productId) {
    return _reviewErrors[productId];
  }

  // Load reviews for a product from API
  Future<void> loadProductReviews(int productId) async {
    _loadingReviews[productId] = true;
    _reviewErrors[productId] = null;
    notifyListeners();

    final response = await ReviewApiService.getProductReviews(productId);

    if (response.success && response.data != null) {
      _productReviews[productId] = response.data!;
    } else {
      _reviewErrors[productId] = response.error ?? 'Failed to load reviews';
    }

    _loadingReviews[productId] = false;
    notifyListeners();
  }

  // Add a review via API
  Future<void> addReview(int productId, int rating, String comment) async {
    final response = await ReviewApiService.saveReview(
      productId: productId,
      userId: 0, // TODO: Get actual user ID
      rating: rating,
      comment: comment,
    );

    if (response.success && response.data != null) {
      _productReviews[productId] = [
        ...getProductReviews(productId),
        response.data!
      ];
      notifyListeners();
    } else {
      throw Exception(response.error ?? 'Failed to add review');
    }
  }

  // Set reviews for a product (used when loading from API)
  void setProductReviews(int productId, List<Review> reviews) {
    _productReviews[productId] = reviews;
    notifyListeners();
  }
}
