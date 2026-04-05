import '../../models/product.dart';
import '../request.dart';
import '../../core/logger.dart';
import 'product_api_service.dart';

/// Wishlist/Favorites API Service
/// Handles all wishlist-related API communication with proper DTO mapping
class WishlistApiService {
  static const String _tag = 'WishlistApiService';

  /// Get user wishlist
  /// GET /wishlist
  static Future<ApiResponse<List<Product>>> getWishlist() async {
    try {
      AppLogger.info(_tag, 'Fetching wishlist');
      final response = await get('wishlist');
      
      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        final wishlistData = data['data'];
        
        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }
        
        if (wishlistData is List) {
          final products = wishlistData
              .map((e) => Product.fromMap(e as Map<String, dynamic>))
              .toList();
          return ApiResponse.success(products);
        }
      }
      
      // Fallback: direct array
      if (data is List) {
        final products = data.map((e) => Product.fromMap(e as Map<String, dynamic>)).toList();
        return ApiResponse.success(products);
      }
      
      return ApiResponse.error('Invalid response format');
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch wishlist', error: e);
      return ApiResponse.error('Failed to fetch wishlist: $e');
    }
  }

  /// Add product to wishlist
  /// POST /wishlist/add
  static Future<ApiResponse<bool>> addToWishlist(int productId) async {
    try {
      AppLogger.info(_tag, 'Adding to wishlist: $productId');
      
      final body = {
        'product_id': productId,
      };
      
      final response = await post('wishlist/add', body);
      
      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        
        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }
        
        return ApiResponse.success(true);
      }
      
      return ApiResponse.success(true);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to add to wishlist', error: e);
      return ApiResponse.error('Failed to add to wishlist: $e');
    }
  }

  /// Remove product from wishlist
  /// DELETE /wishlist/item/:productId
  static Future<ApiResponse<bool>> removeFromWishlist(int productId) async {
    try {
      AppLogger.info(_tag, 'Removing from wishlist: $productId');
      
      final response = await delete('wishlist/item/$productId');
      
      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        
        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }
        
        return ApiResponse.success(true);
      }
      
      return ApiResponse.success(true);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to remove from wishlist', error: e);
      return ApiResponse.error('Failed to remove from wishlist: $e');
    }
  }

  /// Clear entire wishlist
  /// DELETE /wishlist/clear
  static Future<ApiResponse<bool>> clearWishlist() async {
    try {
      AppLogger.info(_tag, 'Clearing wishlist');
      
      final response = await delete('wishlist/clear');
      
      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        
        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }
        
        return ApiResponse.success(true);
      }
      
      return ApiResponse.success(true);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to clear wishlist', error: e);
      return ApiResponse.error('Failed to clear wishlist: $e');
    }
  }
}
