import '../../models/review.dart';
import '../request.dart';
import '../../core/logger.dart';
import 'product_api_service.dart';

/// Review API Service
/// Handles all review-related API communication with proper DTO mapping
class ReviewApiService {
  static const String _tag = 'ReviewApiService';

  /// Get reviews for a product
  /// GET /reviews/:productId
  static Future<ApiResponse<List<Review>>> getProductReviews(
      int productId) async {
    try {
      AppLogger.info(_tag, 'Fetching reviews for product: $productId');
      final response = await get('reviews/$productId');

      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;
        final reviewsData = data['data'];

        if (!success) {
          final errorMessage = data['error'] ?? 'Request failed';
          return ApiResponse.error(errorMessage);
        }

        if (reviewsData is List) {
          final reviews = reviewsData
              .map((e) => Review.fromJson(e as Map<String, dynamic>))
              .toList();
          return ApiResponse.success(reviews);
        }
      }

      // Fallback: direct array
      if (data is List) {
        final reviews = data
            .map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList();
        return ApiResponse.success(reviews);
      }

      return ApiResponse.error('Invalid response format');
    } catch (e) {
      AppLogger.error(_tag, 'Failed to fetch reviews', error: e);
      return ApiResponse.error('Failed to fetch reviews: $e');
    }
  }

  /// Save a new review
  /// POST /reviews/save
  static Future<ApiResponse<Review>> saveReview({
    required int productId,
    required int userId,
    required int rating,
    required String comment,
  }) async {
    try {
      AppLogger.info(_tag, 'Saving review for product: $productId');

      final body = {
        'product_id': productId,
        'user_id': userId,
        'rating': rating,
        'comment': comment,
      };

      final response = await post('reviews/save', body);

      final data = response.data;
      if (data == null) {
        return ApiResponse.error('Empty response from server');
      }

      if (data is Map<String, dynamic>) {
        final success = data['success'] as bool? ?? false;

        if (!success) {
          final errorMessage = data['error'] ?? 'Failed to save review';
          return ApiResponse.error(errorMessage);
        }

        final reviewData = data['data'];
        if (reviewData is Map<String, dynamic>) {
          final review = Review.fromJson(reviewData);
          return ApiResponse.success(review);
        }
      }

      return ApiResponse.error('Invalid response format');
    } catch (e) {
      AppLogger.error(_tag, 'Failed to save review', error: e);
      return ApiResponse.error('Failed to save review: $e');
    }
  }
}
