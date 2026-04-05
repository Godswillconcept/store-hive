import '../../models/user.dart';
import '../request.dart';
import '../../core/logger.dart';
import 'product_api_service.dart';
import 'package:dio/dio.dart';

/// User API Service
/// Handles all user-related API communication with proper DTO mapping
class UserApiService {
  static const String _tag = 'UserApiService';

  /// Login user
  /// POST /user/login
  static Future<ApiResponse<User>> login({
    required String email,
    required String password,
  }) async {
    try {
      AppLogger.info(_tag, 'Logging in user: $email');

      final body = {
        'email': email,
        'password': password,
      };

      final response = await post('user/login', body);
      return _parseUserResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to login', error: e);
      return ApiResponse.error('Failed to login: $e');
    }
  }

  /// Register user with optional image
  /// POST /user/register
  static Future<ApiResponse<User>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    String? address,
    String? gender,
    String? dob,
    String? imagePath,
  }) async {
    try {
      AppLogger.info(_tag, 'Registering user: $email');

      // Use FormData if image is provided, otherwise use regular JSON
      if (imagePath != null) {
        FormData formData = FormData.fromMap({
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (gender != null) 'gender': gender,
          if (dob != null) 'dob': dob,
          'image': await MultipartFile.fromFile(imagePath),
        });

        final response = await post('user/register', formData);
        return _parseUserResponse(response);
      } else {
        final body = {
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (gender != null) 'gender': gender,
          if (dob != null) 'dob': dob,
        };

        final response = await post('user/register', body);
        return _parseUserResponse(response);
      }
    } catch (e) {
      AppLogger.error(_tag, 'Failed to register', error: e);
      return ApiResponse.error('Failed to register: $e');
    }
  }

  /// Get current user profile
  /// GET /user/me
  static Future<ApiResponse<User>> getCurrentUser() async {
    try {
      AppLogger.info(_tag, 'Fetching current user');
      final response = await get('user/me');
      return _parseUserResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch current user', error: e);
      return ApiResponse.error('Failed to fetch current user: $e');
    }
  }

  /// Update user
  /// POST /user/update/:id
  static Future<ApiResponse<User>> updateUser({
    required int userId,
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
    String? image,
  }) async {
    try {
      AppLogger.info(_tag, 'Updating user: $userId');

      final body = <String, dynamic>{
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
        if (image != null) 'image': image,
      };

      final response = await post('user/update/$userId', body);
      return _parseUserResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to update user', error: e);
      return ApiResponse.error('Failed to update user: $e');
    }
  }

  /// Parse user response from server
  static ApiResponse<User> _parseUserResponse(dynamic response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final userData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (userData is Map<String, dynamic>) {
        final user = User.fromMap(userData);
        return ApiResponse.success(user);
      }
    }

    return ApiResponse.error('Invalid response format');
  }
}
