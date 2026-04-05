import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/product.dart';
import '../services/api/product_api_service.dart';

class RecommendationsNotifier extends ChangeNotifier {
  // Related products (same category)
  List<Product> relatedProducts = [];

  // Recently viewed products
  List<Product> recentlyViewed = [];

  // Personalized recommendations
  List<Product> recommendedForYou = [];

  // Loading states
  bool isLoadingRelated = false;
  bool isLoadingRecent = false;
  bool isLoadingRecommended = false;

  String? error;

  late Box<Product> _recentlyViewedBox;
  bool _initialized = false;

  // Initialize
  Future<void> init() async {
    if (_initialized) return;

    try {
      _recentlyViewedBox = await Hive.openBox<Product>('recentlyViewedBox');
      await loadRecentlyViewed();
      _initialized = true;
    } catch (e) {
      error = 'Failed to initialize recommendations: $e';
      notifyListeners();
    }
  }

  // Load related products by category using API Service
  Future<void> loadRelatedProducts(int categoryId, {int limit = 10}) async {
    isLoadingRelated = true;
    error = null;
    notifyListeners();

    final response = await ProductApiService.getProducts(
      categoryId: categoryId,
      limit: limit,
    );

    if (response.success && response.data != null) {
      relatedProducts = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to load related products';
      relatedProducts = [];
    }

    isLoadingRelated = false;
    notifyListeners();
  }

  // Load recently viewed from Hive
  Future<void> loadRecentlyViewed() async {
    if (!_initialized) await init();

    isLoadingRecent = true;
    notifyListeners();

    try {
      recentlyViewed = _recentlyViewedBox.values.toList().reversed.toList();
      error = null;
    } catch (e) {
      error = 'Failed to load recently viewed: $e';
      recentlyViewed = [];
    } finally {
      isLoadingRecent = false;
      notifyListeners();
    }
  }

  // Record a product view
  Future<void> recordProductView(Product product) async {
    if (!_initialized) await init();
    if (product.id == null) return;

    try {
      // Remove if already exists (to move to top)
      await _recentlyViewedBox.delete(product.id);

      // Add to box
      await _recentlyViewedBox.put(product.id, product);

      // Keep only last 20 items
      if (_recentlyViewedBox.length > 20) {
        final keys = _recentlyViewedBox.keys.toList();
        for (var i = 0; i < keys.length - 20; i++) {
          await _recentlyViewedBox.delete(keys[i]);
        }
      }

      // Reload list
      await loadRecentlyViewed();
    } catch (e) {
      debugPrint('Error recording product view: $e');
    }
  }

  // Remove from recently viewed
  Future<void> removeFromRecentlyViewed(int productId) async {
    if (!_initialized) await init();

    try {
      await _recentlyViewedBox.delete(productId);
      recentlyViewed.removeWhere((p) => p.id == productId);
      notifyListeners();
    } catch (e) {
      error = 'Failed to remove from recently viewed: $e';
      notifyListeners();
    }
  }

  // Clear recently viewed
  Future<void> clearRecentlyViewed() async {
    if (!_initialized) await init();

    try {
      await _recentlyViewedBox.clear();
      recentlyViewed = [];
      notifyListeners();
    } catch (e) {
      error = 'Failed to clear recently viewed: $e';
      notifyListeners();
    }
  }

  // Load personalized recommendations using API Service
  Future<void> loadRecommendedForYou() async {
    isLoadingRecommended = true;
    error = null;
    notifyListeners();

    final response = await ProductApiService.getLatestProducts();

    if (response.success && response.data != null) {
      recommendedForYou = response.data!;

      // Fallback: use recently viewed categories for recommendations
      if (recommendedForYou.isEmpty && recentlyViewed.isNotEmpty) {
        final recentCategory = recentlyViewed.first.categoryId;
        if (recentCategory != null) {
          final relatedResponse = await ProductApiService.getProducts(
            categoryId: recentCategory,
            limit: 10,
          );
          if (relatedResponse.success && relatedResponse.data != null) {
            relatedProducts = relatedResponse.data!;
            recommendedForYou = relatedProducts;
          }
        }
      }

      error = null;
    } else {
      error = response.error ?? 'Failed to load recommendations';
      recommendedForYou = [];
    }

    isLoadingRecommended = false;
    notifyListeners();
  }

  // Refresh all recommendations
  Future<void> refresh() async {
    await loadRecentlyViewed();
    await loadRecommendedForYou();
  }
}
