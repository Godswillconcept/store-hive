import 'package:flutter/material.dart';
import '../services/request.dart';

class DashboardStats {
  final String title;
  final String value;
  final String change;
  final bool isPositive;

  DashboardStats({
    required this.title,
    required this.value,
    required this.change,
    required this.isPositive,
  });

  factory DashboardStats.fromMap(Map<String, dynamic> map) {
    return DashboardStats(
      title: map['title'] ?? '',
      value: map['value'] ?? '',
      change: map['change'] ?? '',
      isPositive: map['isPositive'] ?? true,
    );
  }
}

class DashboardNotifier with ChangeNotifier {
  List<DashboardStats> stats = [];
  List<dynamic> salesHistory = [];
  bool isLoading = false;
  String? error;

  Future<void> fetchStats() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('admin/dashboard/stats');
      if (response.data['success'] == true) {
        final data = response.data['data'];
        stats = (data['stats'] as List)
            .map((item) => DashboardStats.fromMap(item))
            .toList();
        salesHistory = data['salesHistory'] ?? [];
      } else {
        error = "Failed to load dashboard data";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
