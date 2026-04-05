import 'package:dio/dio.dart';
import '../../models/product.dart';
import '../request.dart';
import '../../core/logger.dart';

/// Product API Service
/// Handles all product-related API communication with proper DTO mapping
class ProductApiService {
  static const String _tag = 'ProductApiService';

  /// Get paginated products with optional filters
  /// GET /products
  static Future<ApiResponse<List<Product>>> getProducts({
    int? categoryId,
    String? search,
    int page = 1,
    int limit = 12,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      AppLogger.info(_tag, 'Fetching products with params: $queryParams');

      final response = await get('products', queryParams);
      return _parseProductListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch products', error: e);
      return ApiResponse.error('Failed to fetch products: $e');
    }
  }

  /// Get latest products
  /// GET /products/latest
  static Future<ApiResponse<List<Product>>> getLatestProducts() async {
    try {
      AppLogger.info(_tag, 'Fetching latest products');
      final response = await get('products/latest');
      return _parseProductListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch latest products', error: e);
      return ApiResponse.error('Failed to fetch latest products: $e');
    }
  }

  /// Get top deals
  /// GET /products/top-deals
  static Future<ApiResponse<List<Product>>> getTopDeals() async {
    try {
      AppLogger.info(_tag, 'Fetching top deals');
      final response = await get('products/top-deals');
      return _parseProductListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch top deals', error: e);
      return ApiResponse.error('Failed to fetch top deals: $e');
    }
  }

  /// Get product detail by ID
  /// GET /products/detail/:id
  static Future<ApiResponse<Product>> getProductDetail(int id) async {
    try {
      AppLogger.info(_tag, 'Fetching product detail for ID: $id');
      final response = await get('products/detail/$id');
      return _parseProductResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch product detail', error: e);
      return ApiResponse.error('Failed to fetch product detail: $e');
    }
  }

  /// Search products
  /// GET /products/search?search=query
  static Future<ApiResponse<List<Product>>> searchProducts(String query) async {
    try {
      AppLogger.info(_tag, 'Searching products: $query');
      final response = await get('products/search', {'search': query});
      return _parseProductListResponse(response);
    } catch (e) {
      AppLogger.error(_tag, 'Failed to search products', error: e);
      return ApiResponse.error('Failed to search products: $e');
    }
  }

  /// Parse product list response from server
  /// Server returns: { success: true, data: [...], meta: {...} }
  static ApiResponse<List<Product>> _parseProductListResponse(
      Response response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    // Handle server response structure: { success: true, data: [...] }
    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final productsData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (productsData is List) {
        final products = productsData
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();

        final meta = data['meta'] as Map<String, dynamic>?;
        return ApiResponse.success(products, meta: meta);
      }
    }

    // Fallback: direct array response
    if (data is List) {
      final products =
          data.map((e) => Product.fromMap(e as Map<String, dynamic>)).toList();
      return ApiResponse.success(products);
    }

    return ApiResponse.error('Invalid response format');
  }

  /// Parse single product response
  /// Server returns: { success: true, data: {...} }
  static ApiResponse<Product> _parseProductResponse(Response response) {
    final data = response.data;

    if (data == null) {
      return ApiResponse.error('Empty response from server');
    }

    // Handle server response structure: { success: true, data: {...} }
    if (data is Map<String, dynamic>) {
      final success = data['success'] as bool? ?? false;
      final productData = data['data'];

      if (!success) {
        final errorMessage = data['error'] ?? 'Request failed';
        return ApiResponse.error(errorMessage);
      }

      if (productData is Map<String, dynamic>) {
        final product = Product.fromMap(productData);
        return ApiResponse.success(product);
      }
    }

    // Fallback: direct object response
    if (data is Map<String, dynamic>) {
      final product = Product.fromMap(data);
      return ApiResponse.success(product);
    }

    return ApiResponse.error('Invalid response format');
  }
}

/// Generic API Response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final Map<String, dynamic>? meta;

  ApiResponse._({
    required this.success,
    this.data,
    this.error,
    this.meta,
  });

  factory ApiResponse.success(T data, {Map<String, dynamic>? meta}) {
    return ApiResponse._(
      success: true,
      data: data,
      meta: meta,
    );
  }

  factory ApiResponse.error(String error) {
    return ApiResponse._(
      success: false,
      error: error,
    );
  }

  bool get hasData => data != null;
  bool get hasError => error != null;
}
