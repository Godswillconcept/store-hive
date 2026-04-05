import 'package:intl/intl.dart';

class Review {
  final String id;
  final String productId;
  final String userId;
  final double rating;
  final String comment;
  final DateTime reviewDate;

  // User info - these would typically come from a user service or be included in the review response
  String? userName;
  String? userAvatar;

  Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.reviewDate,
    this.userName,
    this.userAvatar,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    // Parse the review date, handling various formats
    DateTime reviewDate;
    try {
      reviewDate = json['review_date'] != null 
          ? DateTime.parse(json['review_date']) 
          : (json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now());
    } catch (e) {
      reviewDate = DateTime.now(); // Fallback to now if parsing fails
    }

    // Extract user info from the nested 'user' object if present
    final userMap = json['User'] ?? json['user'];
    String? userName;
    String? userAvatar;
    
    if (userMap != null) {
      userName = userMap['name'] ?? userMap['username'] ?? '${userMap['first_name'] ?? ''} ${userMap['last_name'] ?? ''}'.trim();
      userAvatar = userMap['image'] ?? userMap['avatar'];
    }

    return Review(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      productId: (json['product_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      rating: (json['rating'] is String)
          ? double.tryParse(json['rating']) ?? 0.0
          : (json['rating']?.toDouble() ?? 0.0),
      comment: json['comment'] ?? '',
      reviewDate: reviewDate,
      userName: userName ?? json['user_name'] ?? 'Anonymous',
      userAvatar: userAvatar ?? json['user_avatar'] ??
          'https://randomuser.me/api/portraits/lego/1.jpg',
    );
  }

  // Get a user-friendly date format
  String getFormattedDate() {
    final now = DateTime.now();
    final difference = now.difference(reviewDate);

    // If less than a day, show "today" or "X hours ago"
    if (difference.inDays < 1) {
      if (difference.inHours < 1) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    }
    // If less than a week, show "X days ago"
    else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }
    // If less than a month, show "X weeks ago"
    else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    }
    // Otherwise show the date
    else {
      return DateFormat('MMM d, yyyy').format(reviewDate);
    }
  }
}
