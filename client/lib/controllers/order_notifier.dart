import 'package:flutter/material.dart';
import '../core/logger.dart';
import '../models/order.dart';
import '../services/api/order_api_service.dart';

class OrderNotifier with ChangeNotifier {
  List<Order> orderList = [];
  bool isLoading = false;
  String? error;
  String? _currentUserId;

  Future<void> fetchData(String userId) async {
    _currentUserId = userId;
    isLoading = true;
    error = null;
    notifyListeners();

    final response = await OrderApiService.getOrdersByUser(userId);

    if (response.success && response.data != null) {
      orderList = response.data!;
      error = null;
    } else {
      error = response.error ?? 'Failed to fetch orders';
      AppLogger.error('OrderNotifier',
          'Order sync failed for user $userId: ${response.error}');
    }

    isLoading = false;
    notifyListeners();
  }

  /// Re-fetches orders for the currently logged-in user.
  Future<void> refresh() async {
    if (_currentUserId != null) {
      await fetchData(_currentUserId!);
    }
  }

  // Set orders directly (used after API fetch)
  void setOrders(List<Order> orders) {
    orderList = orders;
    notifyListeners();
  }

  // adding order
  addOrder(Order order) {
    orderList.add(order);
    notifyListeners();
  }

  // loading order from the database into provider
  OrderNotifier.all(List<Order> orders) {
    orderList = orders;
    notifyListeners();
  }

  // delete order
  deleteOrder(Order order) {
    orderList.remove(order);
    notifyListeners();
  }

  // clear order
  clearOrder() {
    orderList.clear();
    notifyListeners();
  }
}
