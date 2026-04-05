import '../../models/cart.dart';
import '../request.dart';
import '../../core/logger.dart';
import 'product_api_service.dart';

/// Cart API Service
/// Handles all cart-related API communication with proper DTO mapping
class CartApiService {
  static const String _tag = 'CartApiService';

  /// Get user cart
  /// GET /cart
  static Future<ApiResponse<Cart>> getCart() async {
    try {
      AppLogger.info(_tag, 'Fetching cart');
      final response = await get('cart');
      
      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        final cartData = data['data'];
        
        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }
        
        if (cartData is Map<String, dynamic>) {
          final cart = Cart.fromMap(cartData);
          return ApiResponse.success(cart);
        }
      }
      
      return ApiResponse.error('Invalid response format');
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch cart', error: e);
      return ApiResponse.error('Failed to fetch cart: $e');
    }
  }

  /// Add item to cart
  /// POST /cart/add
  static Future<ApiResponse<Cart>> addToCart({
    required int productId,
    required int quantity,
  }) async {
    try {
      AppLogger.info(_tag, 'Adding to cart: productId=$productId, qty=$quantity');
      
      final body = {
        'product_id': productId,
        'quantity': quantity,
      };
      
      final response = await post('cart/add', body);
      return _parseCartResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to add to cart', error: e);
      return ApiResponse.error('Failed to add to cart: $e');
    }
  }

  /// Update cart item quantity
  /// POST /cart/update/:id
  static Future<ApiResponse<Cart>> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    try {
      AppLogger.info(_tag, 'Updating cart item: $cartItemId, qty=$quantity');
      
      final body = {
        'quantity': quantity,
      };
      
      final response = await post('cart/update/$cartItemId', body);
      return _parseCartResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to update cart', error: e);
      return ApiResponse.error('Failed to update cart: $e');
    }
  }

  /// Remove item from cart
  /// DELETE /cart/item/:id
  static Future<ApiResponse<bool>> removeFromCart(int cartItemId) async {
    try {
      AppLogger.info(_tag, 'Removing from cart: $cartItemId');
      
      final response = await delete('cart/item/$cartItemId');
      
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
      AppLogger.error(_tag, 'Failed to remove from cart', error: e);
      return ApiResponse.error('Failed to remove from cart: $e');
    }
  }

  /// Parse cart response
  static ApiResponse<Cart> _parseCartResponse(dynamic response) {
    final data = response.data;
    
    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final cartData = data['data'];
      
      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }
      
      if (cartData is Map<String, dynamic>) {
        final cart = Cart.fromMap(cartData);
        return ApiResponse.success(cart);
      }
    }
    
    return ApiResponse.error('Invalid response format');
  }
}
