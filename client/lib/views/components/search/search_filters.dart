// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/search_notifier.dart';
import '../../utils/constant.dart';

class SearchFilters extends StatelessWidget {
  const SearchFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchNotifier>(
      builder: (context, searchNotifier, child) {
        return Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => searchNotifier.clearFilters(),
                    child: Text('Clear All'),
                  ),
                ],
              ),
              Divider(),
              // Price Range
              Text(
                'Price Range',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Min',
                        prefixText: '\$',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        final min = double.tryParse(value);
                        searchNotifier.setPriceRange(
                          min,
                          searchNotifier.maxPriceFilter,
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 16),
                  Text('to'),
                  SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Max',
                        prefixText: '\$',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        final max = double.tryParse(value);
                        searchNotifier.setPriceRange(
                          searchNotifier.minPriceFilter,
                          max,
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              // Minimum Rating
              Text(
                'Minimum Rating',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [1, 2, 3, 4, 5].map((rating) {
                  final isSelected = searchNotifier.minRatingFilter == rating.toDouble();
                  return GestureDetector(
                    onTap: () {
                      if (isSelected) {
                        searchNotifier.setMinRating(null);
                      } else {
                        searchNotifier.setMinRating(rating.toDouble());
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? appBarBg : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? appBarBg : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            size: 16,
                            color: isSelected ? Colors.white : Colors.amber,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '$rating+',
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 20),
              // Sort Order
              Text(
                'Sort By',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _buildSortChip(
                    context,
                    'Relevance',
                    SortOrder.relevance,
                    searchNotifier,
                  ),
                  _buildSortChip(
                    context,
                    'Price: Low to High',
                    SortOrder.priceLowToHigh,
                    searchNotifier,
                  ),
                  _buildSortChip(
                    context,
                    'Price: High to Low',
                    SortOrder.priceHighToLow,
                    searchNotifier,
                  ),
                  _buildSortChip(
                    context,
                    'Highest Rated',
                    SortOrder.rating,
                    searchNotifier,
                  ),
                  _buildSortChip(
                    context,
                    'Newest',
                    SortOrder.newest,
                    searchNotifier,
                  ),
                ],
              ),
              SizedBox(height: 20),
              // Apply Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: appBarBg,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Apply Filters',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortChip(
    BuildContext context,
    String label,
    SortOrder order,
    SearchNotifier notifier,
  ) {
    final isSelected = notifier.sortOrder == order;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          notifier.setSortOrder(order);
        }
      },
      selectedColor: appBarBg,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
      ),
    );
  }
}
