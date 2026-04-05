import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';
import '../services/api/wishlist_api_service.dart';
import '../core/logger.dart';

class FavoritesNotifier extends ChangeNotifier {
  List<Product> favoriteProducts = [];
  bool isLoading = false;
  String? error;

  late Box<Product> _favoritesBox;
  bool _initialized = false;
  bool _syncEnabled = true; // Enable/disable server sync

  // Initialize and load favorites
  Future<void> init() async {
    if (_initialized) return;

    try {
      _favoritesBox = await Hive.openBox<Product>('favoritesBox');
      await loadFavorites();
      _initialized = true;
    } catch (e) {
      error = 'Failed to initialize favorites: $e';
      notifyListeners();
    }
  }

  // Load favorites from Hive and optionally sync with server
  Future<void> loadFavorites() async {
    isLoading = true;
    notifyListeners();

    try {
      // Load from local storage first
      favoriteProducts = _favoritesBox.values.toList();
      error = null;

      // Sync with server if enabled
      if (_syncEnabled) {
        await _syncWithServer();
      }
    } catch (e) {
      error = 'Failed to load favorites: $e';
      favoriteProducts = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Sync favorites with server
  Future<void> _syncWithServer() async {
    try {
      final response = await WishlistApiService.getWishlist();

      if (response.success && response.data != null) {
        // Update local storage with server data
        final serverProducts = response.data!;

        // Clear and repopulate local box
        await _favoritesBox.clear();
        for (final product in serverProducts) {
          if (product.id != null) {
            await _favoritesBox.put(product.id, product);
          }
        }

        favoriteProducts = serverProducts;
      }
    } catch (e) {
      // Silently fail sync - local data is still available
      AppLogger.debug('Favorites', 'Server sync failed: $e');
    }
  }

  // Toggle favorite status
  Future<void> toggleFavorite(Product product) async {
    if (!_initialized) await init();

    final isFav = isFavorite(product.id);

    if (isFav) {
      await removeFromFavorites(product.id!);
    } else {
      await addToFavorites(product);
    }
  }

  // Add to favorites
  Future<void> addToFavorites(Product product) async {
    if (!_initialized) await init();

    if (product.id == null) return;

    try {
      // Add to local storage first
      await _favoritesBox.put(product.id, product);

      if (!favoriteProducts.any((p) => p.id == product.id)) {
        favoriteProducts.add(product);
        notifyListeners();
      }

      // Sync with server
      if (_syncEnabled) {
        final response = await WishlistApiService.addToWishlist(product.id!);
        if (!response.success) {
          AppLogger.debug(
              'Favorites', 'Failed to sync add to server: ${response.error}');
        }
      }

      error = null;
    } catch (e) {
      error = 'Failed to add to favorites: $e';
      notifyListeners();
    }
  }

  // Remove from favorites
  Future<void> removeFromFavorites(int productId) async {
    if (!_initialized) await init();

    try {
      // Remove from local storage
      await _favoritesBox.delete(productId);
      favoriteProducts.removeWhere((p) => p.id == productId);

      // Sync with server
      if (_syncEnabled) {
        final response = await WishlistApiService.removeFromWishlist(productId);
        if (!response.success) {
          AppLogger.debug('Favorites',
              'Failed to sync remove to server: ${response.error}');
        }
      }

      error = null;
      notifyListeners();
    } catch (e) {
      error = 'Failed to remove from favorites: $e';
      notifyListeners();
    }
  }

  // Check if product is favorite
  bool isFavorite(int? productId) {
    if (productId == null) return false;
    return favoriteProducts.any((p) => p.id == productId);
  }

  // Clear all favorites
  Future<void> clearFavorites() async {
    if (!_initialized) await init();

    try {
      // Clear local storage
      await _favoritesBox.clear();
      favoriteProducts = [];

      // Sync with server
      if (_syncEnabled) {
        final response = await WishlistApiService.clearWishlist();
        if (!response.success) {
          AppLogger.debug(
              'Favorites', 'Failed to sync clear to server: ${response.error}');
        }
      }

      error = null;
      notifyListeners();
    } catch (e) {
      error = 'Failed to clear favorites: $e';
      notifyListeners();
    }
  }

  // Get favorites count
  int get favoriteCount => favoriteProducts.length;

  // Move product to cart (remove from favorites)
  Future<Product?> moveToCart(int productId) async {
    if (!_initialized) await init();

    final product = favoriteProducts.firstWhere(
      (p) => p.id == productId,
      orElse: () => Product(
        name: '',
        description: '',
        categoryId: null,
        price: '0',
      ),
    );

    if (product.name.isEmpty) return null;

    await removeFromFavorites(productId);
    return product;
  }

  // Refresh favorites
  Future<void> refresh() => loadFavorites();
}
