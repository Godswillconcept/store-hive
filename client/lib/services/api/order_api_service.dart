import '../../models/order.dart';
import '../request.dart';
import '../../core/logger.dart';
import 'product_api_service.dart';

/// Order API Service
/// Handles all order-related API communication with proper DTO mapping
class OrderApiService {
  static const String _tag = 'OrderApiService';

  /// Get orders by user ID
  /// GET /orders/user/:user_id
  static Future<ApiResponse<List<Order>>> getOrdersByUser(String userId) async {
    try {
      AppLogger.info(_tag, 'Fetching orders for user: $userId');
      final response = await get('orders/user/$userId');
      return _parseOrderListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch orders', error: e);
      return ApiResponse.error('Failed to fetch orders: $e');
    }
  }

  /// Save a new order
  /// POST /orders/save
  static Future<ApiResponse<Order>> saveOrder(Order order) async {
    try {
      AppLogger.info(_tag, 'Saving order');

      final response = await post('orders/save', order.toMap());
      return _parseOrderResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to save order', error: e);
      return ApiResponse.error('Failed to save order: $e');
    }
  }

  /// Parse order list response
  static ApiResponse<List<Order>> _parseOrderListResponse(dynamic response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final ordersData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (ordersData is List) {
        final orders = ordersData
            .map((e) => Order.fromMap(e as Map<String, dynamic>))
            .toList();
        return ApiResponse.success(orders);
      }
    }

    // Fallback: direct array
    if (data is List) {
      final orders =
          data.map((e) => Order.fromMap(e as Map<String, dynamic>)).toList();
      return ApiResponse.success(orders);
    }

    return ApiResponse.error('Invalid response format');
  }

  /// Parse single order response
  static ApiResponse<Order> _parseOrderResponse(dynamic response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final orderData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (orderData is Map<String, dynamic>) {
        final order = Order.fromMap(orderData);
        return ApiResponse.success(order);
      }
    }

    return ApiResponse.error('Invalid response format');
  }
}
