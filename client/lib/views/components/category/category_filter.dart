// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/category_notifier.dart';
import '../../../core/api_config.dart';
import '../../../models/category.dart';
import '../../utils/constant.dart';

class CategoryFilter extends StatelessWidget {
  final int? selectedCategoryId;
  final int? selectedSubcategoryId;
  final Function(int? categoryId, int? subcategoryId)? onSelectionChanged;
  final bool showSubcategories;

  const CategoryFilter({
    super.key,
    this.selectedCategoryId,
    this.selectedSubcategoryId,
    this.onSelectionChanged,
    this.showSubcategories = true,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryNotifier>(
      builder: (context, categoryNotifier, child) {
        final categories = categoryNotifier.categoryList
            .where((c) => c.parentId == null)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main categories horizontal list
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = category.id == selectedCategoryId;

                  return Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: _buildCategoryChip(
                      context,
                      category: category,
                      isSelected: isSelected,
                      onTap: () {
                        final newCategoryId = isSelected ? null : category.id;
                        onSelectionChanged?.call(newCategoryId, null);
                      },
                    ),
                  );
                },
              ),
            ),

            // Subcategories
            if (showSubcategories && selectedCategoryId != null) ...[
              Divider(height: 1),
              _buildSubcategoriesSection(context, selectedCategoryId!),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCategoryChip(
    BuildContext context, {
    required Category category,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        width: 80,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? appBarBg : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? appBarBg : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: appBarBg.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Category icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: category.icon != null && category.icon!.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        _getImageUrl(category.icon!),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.category,
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade600,
                            size: 20,
                          );
                        },
                      ),
                    )
                  : Icon(
                      Icons.category,
                      color: isSelected ? Colors.white : Colors.grey.shade600,
                      size: 20,
                    ),
            ),
            SizedBox(height: 6),
            // Category name
            Text(
              category.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubcategoriesSection(
      BuildContext context, int parentCategoryId) {
    return Consumer<CategoryNotifier>(
      builder: (context, categoryNotifier, child) {
        final parentCategory = categoryNotifier.categoryList.firstWhere(
            (c) => c.id == parentCategoryId,
            orElse: () => Category(name: '', description: ''));

        final subcategories = categoryNotifier.categoryList
            .where((c) => c.parentId == parentCategoryId)
            .toList();

        if (subcategories.isEmpty && parentCategory.children.isEmpty) {
          return SizedBox.shrink();
        }

        // Combine database subcategories with children from parent
        final allSubcategories = <Category>[
          ...subcategories,
          ...parentCategory.children,
        ];

        // Remove duplicates by id
        final uniqueSubcategories = <Category>[];
        final seenIds = <int>{};
        for (final cat in allSubcategories) {
          final catId = cat.id;
          if (catId != null && !seenIds.contains(catId)) {
            seenIds.add(catId);
            uniqueSubcategories.add(cat);
          }
        }

        return Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          color: Colors.grey.shade50,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subcategories',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    if (selectedSubcategoryId != null)
                      TextButton(
                        onPressed: () =>
                            onSelectionChanged?.call(selectedCategoryId, null),
                        child: Text('Clear'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: uniqueSubcategories.length,
                  itemBuilder: (context, index) {
                    final subcategory = uniqueSubcategories[index];
                    final isSelected = subcategory.id == selectedSubcategoryId;

                    return Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(subcategory.name),
                        selected: isSelected,
                        onSelected: (selected) {
                          final newSubcategoryId =
                              selected ? subcategory.id : null;
                          onSelectionChanged?.call(
                              selectedCategoryId, newSubcategoryId);
                        },
                        selectedColor: appBarBg,
                        labelStyle: TextStyle(
                          color:
                              isSelected ? Colors.white : Colors.grey.shade700,
                          fontSize: 13,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? appBarBg : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }

    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    if (imagePath.startsWith('/')) {
      return '${ApiConfig.clientBaseUrl}$imagePath';
    }

    return '${ApiConfig.clientBaseUrl}/$imagePath';
  }
}

// Standalone category chip for use in other widgets
class CategoryChip extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showIcon;

  const CategoryChip({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? appBarBg : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? appBarBg : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              if (category.icon?.isNotEmpty == true)
                ClipOval(
                  child: Image.network(
                    category.icon!,
                    width: 20,
                    height: 20,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.category,
                        size: 18,
                        color: isSelected ? Colors.white : Colors.grey.shade600,
                      );
                    },
                  ),
                ),
              SizedBox(width: 8),
            ],
            Text(
              category.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
