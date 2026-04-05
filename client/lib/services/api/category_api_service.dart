import 'package:dio/dio.dart';
import '../../models/category.dart';
import '../request.dart';
import '../../core/logger.dart';
import 'product_api_service.dart';

/// Category API Service
/// Handles all category-related API communication with proper DTO mapping
class CategoryApiService {
  static const String _tag = 'CategoryApiService';

  /// Get all parent categories with nested children
  /// GET /categories/parents
  static Future<ApiResponse<List<Category>>> getParentCategories() async {
    try {
      AppLogger.info(_tag, 'Fetching parent categories');
      final response = await get('categories/parents');
      return _parseCategoryListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch parent categories', error: e);
      return ApiResponse.error('Failed to fetch parent categories: $e');
    }
  }

  /// Get all categories (admin endpoint)
  /// GET /categories
  static Future<ApiResponse<List<Category>>> getAllCategories({
    int page = 1,
    int limit = 12,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      AppLogger.info(_tag, 'Fetching all categories with params: $queryParams');
      final response = await get('categories', queryParams);
      return _parseCategoryListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch categories', error: e);
      return ApiResponse.error('Failed to fetch categories: $e');
    }
  }

  /// Get category detail by ID
  /// GET /categories/detail/:id
  static Future<ApiResponse<Category>> getCategoryDetail(int id) async {
    try {
      AppLogger.info(_tag, 'Fetching category detail for ID: $id');
      final response = await get('categories/detail/$id');
      return _parseCategoryResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch category detail', error: e);
      return ApiResponse.error('Failed to fetch category detail: $e');
    }
  }

  /// Get products by category ID
  /// GET /categories/products/:id
  static Future<ApiResponse<CategoryProductsResponse>> getProductsByCategory(
      int id) async {
    try {
      AppLogger.info(_tag, 'Fetching products for category ID: $id');
      final response = await get('categories/products/$id');

      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        final responseData = data['data'];

        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }

        if (responseData is List) {
          // Response is a list of products
          final products =
              responseData.map((e) => e as Map<String, dynamic>).toList();
          return ApiResponse.success(
            CategoryProductsResponse(products: products),
          );
        } else if (responseData is Map<String, dynamic>) {
          // Response includes category info with products
          final category = Category.fromMap(responseData);
          final productsData = responseData['products'] as List? ?? [];
          final products =
              productsData.map((e) => e as Map<String, dynamic>).toList();

          return ApiResponse.success(
            CategoryProductsResponse(
              category: category,
              products: products,
            ),
          );
        }
      }

      return ApiResponse.error('Invalid response format');
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch category products', error: e);
      return ApiResponse.error('Failed to fetch category products: $e');
    }
  }

  /// Parse category list response
  static ApiResponse<List<Category>> _parseCategoryListResponse(
      Response response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final categoriesData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (categoriesData is List) {
        final categories = categoriesData
            .map((e) => Category.fromMap(e as Map<String, dynamic>))
            .toList();

        final meta = data['meta'] as Map<String, dynamic>?;
        return ApiResponse.success(categories, meta: meta);
      }
    }

    // Fallback: direct array
    if (data is List) {
      final categories =
          data.map((e) => Category.fromMap(e as Map<String, dynamic>)).toList();
      return ApiResponse.success(categories);
    }

    return ApiResponse.error('Invalid response format');
  }

  /// Parse single category response
  static ApiResponse<Category> _parseCategoryResponse(Response response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final categoryData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (categoryData is Map<String, dynamic>) {
        final category = Category.fromMap(categoryData);
        return ApiResponse.success(category);
      }
    }

    // Fallback: direct object
    if (data is Map<String, dynamic>) {
      final category = Category.fromMap(data);
      return ApiResponse.success(category);
    }

    return ApiResponse.error('Invalid response format');
  }
}

/// Helper class for category products response
class CategoryProductsResponse {
  final Category? category;
  final List<Map<String, dynamic>> products;

  CategoryProductsResponse({
    this.category,
    required this.products,
  });
}
