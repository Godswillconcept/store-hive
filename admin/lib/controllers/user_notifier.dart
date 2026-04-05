import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/request.dart';

class UserNotifier extends ChangeNotifier {
  List<User> userList = [];
  bool isLoading = false;
  String? error;

  // Fetch users from API
  Future<void> fetchUsers() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await get('users');
      final data = response.data;

      if (data is Map && data['data'] != null) {
        userList = (data['data'] as List)
            .map((e) => User.fromMap(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        userList =
            data.map((e) => User.fromMap(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      error = 'Failed to load users: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Refresh users
  Future<void> refresh() => fetchUsers();

  // adding user
  addUser(User user) {
    userList.add(user);
    notifyListeners();
  }

  // deleting user
  deleteUser(User user) {
    userList.remove(user);
    notifyListeners();
  }

  // loading user from the database into provider
  UserNotifier.all(List<User> users) {
    userList = users;
    notifyListeners();
  }

  // Update user
  updateUser(int id, User updatedUser) {
    final index = userList.indexWhere((u) => u.id == id);
    if (index != -1) {
      userList[index] = updatedUser;
      notifyListeners();
    }
  }
}
