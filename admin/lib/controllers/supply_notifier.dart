import 'package:flutter/material.dart';
import '../models/supply.dart';
import '../services/request.dart';

class SupplyNotifier extends ChangeNotifier {
  List<Supply> supplyList = [];
  bool isLoading = false;
  String? error;

  // Fetch supplies from API
  Future<void> fetchSupplies() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('supplies');
      final data = response.data;

      if (data is Map && data['data'] != null) {
        supplyList = (data['data'] as List)
            .map((e) => Supply.fromMap(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        supplyList =
            data.map((e) => Supply.fromMap(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      error = 'Failed to load supplies: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Refresh supplies
  Future<void> refresh() => fetchSupplies();

  // adding supply
  addSupply(Supply supply) {
    supplyList.add(supply);
    notifyListeners();
  }

  // deleting supply
  deleteSupply(Supply supply) {
    supplyList.remove(supply);
    notifyListeners();
  }

  // loading supply from the database into provider
  SupplyNotifier.all(List<Supply> supplies) {
    supplyList = supplies;
    notifyListeners();
  }

  // Update supply
  updateSupply(int id, Supply updatedSupply) {
    final index = supplyList.indexWhere((s) => s.id == id);
    if (index != -1) {
      supplyList[index] = updatedSupply;
      notifyListeners();
    }
  }
}
