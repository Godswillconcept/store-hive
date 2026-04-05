import 'package:flutter/material.dart';
import '../models/vendor.dart';
import '../services/request.dart';

class VendorNotifier extends ChangeNotifier {
  List<Vendor> vendorList = [];
  bool isLoading = false;
  String? error;

  // Fetch vendors from API
  Future<void> fetchVendors() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('vendors');
      final data = response.data;

      if (data is Map && data['data'] != null) {
        vendorList = (data['data'] as List)
            .map((e) => Vendor.fromMap(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        vendorList =
            data.map((e) => Vendor.fromMap(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      error = 'Failed to load vendors: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Refresh vendors
  Future<void> refresh() => fetchVendors();

  // adding vendor
  addVendor(Vendor vendor) {
    vendorList.add(vendor);
    notifyListeners();
  }

  // deleting vendor
  deleteVendor(Vendor vendor) {
    vendorList.remove(vendor);
    notifyListeners();
  }

  // loading vendor from the database into provider
  VendorNotifier.all(List<Vendor> vendors) {
    vendorList = vendors;
    notifyListeners();
  }

  // Update vendor
  updateVendor(int id, Vendor updatedVendor) {
    final index = vendorList.indexWhere((v) => v.id == id);
    if (index != -1) {
      vendorList[index] = updatedVendor;
      notifyListeners();
    }
  }
}
