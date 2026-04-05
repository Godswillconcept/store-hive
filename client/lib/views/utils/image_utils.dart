import '../../core/api_config.dart';

/// Helper function to build image URLs
/// Handles both relative paths (prepends base URL) and absolute URLs (returns as-is)
String buildImageUrl(String? imagePath) {
  if (imagePath == null || imagePath.isEmpty) {
    return '';
  }
  // If it's already an absolute URL (starts with http), return as-is
  if (imagePath.startsWith('http')) {
    return imagePath;
  }
  // Otherwise, prepend the base URL
  return ApiConfig.clientBaseUrl + imagePath;
}
