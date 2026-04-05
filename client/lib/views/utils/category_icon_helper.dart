import 'package:flutter/material.dart';

/// Maps category names or icon identifiers to Material Icons
/// Falls back to a default icon if no match is found
class CategoryIconHelper {
  static const Map<String, IconData> _iconMap = {
    // Common category names
    'electronics': Icons.devices,
    'clothing': Icons.checkroom,
    'fashion': Icons.checkroom,
    'home': Icons.home,
    'furniture': Icons.chair,
    'beauty': Icons.face,
    'sports': Icons.sports,
    'books': Icons.book,
    'food': Icons.restaurant,
    'grocery': Icons.local_grocery_store,
    'toys': Icons.toys,
    'health': Icons.local_hospital,
    'automotive': Icons.directions_car,
    'pet': Icons.pets,
    'baby': Icons.baby_changing_station,
    'office': Icons.business,
    'garden': Icons.yard,
    'tools': Icons.build,
    'jewelry': Icons.diamond,
    'shoes': Icons.shopping_bag,
    'bags': Icons.shopping_bag,
    'accessories': Icons.watch,
    'phones': Icons.phone_android,
    'computers': Icons.computer,
    'kitchen': Icons.kitchen,
    'appliances': Icons.kitchen,
    'music': Icons.music_note,
    'games': Icons.games,
    'art': Icons.palette,
    'camera': Icons.camera_alt,
    'travel': Icons.flight,
    'outdoor': Icons.outdoor_grill,
    'fitness': Icons.fitness_center,
    'default': Icons.category,
  };

  /// Get an IconData for a category based on its name or icon string
  static IconData getIcon(String? nameOrIcon) {
    if (nameOrIcon == null || nameOrIcon.isEmpty) {
      return Icons.category;
    }

    // Normalize the input
    final normalized = nameOrIcon.toLowerCase().trim();

    // Check if it's a direct match in our map
    if (_iconMap.containsKey(normalized)) {
      return _iconMap[normalized]!;
    }

    // Try partial matching
    for (final entry in _iconMap.entries) {
      if (normalized.contains(entry.key) || entry.key.contains(normalized)) {
        return entry.value;
      }
    }

    // Default fallback
    return Icons.category;
  }

  /// Build a widget for the category icon
  static Widget buildIconWidget(
    String? nameOrIcon, {
    double size = 24,
    Color? color,
    Color? backgroundColor,
    double? iconSize,
  }) {
    final iconData = getIcon(nameOrIcon);

    if (backgroundColor != null) {
      return CircleAvatar(
        backgroundColor: backgroundColor,
        child: Icon(
          iconData,
          size: iconSize ?? size * 0.6,
          color: color,
        ),
      );
    }

    return Icon(
      iconData,
      size: size,
      color: color,
    );
  }
}
