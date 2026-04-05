// ignore_for_file: prefer_const_constructors, library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/search_notifier.dart';
import '../../utils/constant.dart';
import '../deal/product_card.dart';
import '../products/product_detail.dart';
import 'search_filters.dart';

class SearchPage extends StatefulWidget {
  final String search;
  const SearchPage({super.key, required this.search});

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchNotifier>().search(widget.search);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bodyBg,
      appBar: AppBar(
        title: Text("Search Results"),
        backgroundColor: appBarBg,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => SearchFilters(),
              );
            },
          ),
        ],
      ),
      body: Consumer<SearchNotifier>(
        builder: (context, searchNotifier, child) {
          if (searchNotifier.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (searchNotifier.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64, color: Colors.red.shade300),
                  SizedBox(height: 16),
                  Text(
                    'Search failed',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    searchNotifier.error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => searchNotifier.search(widget.search),
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final results = searchNotifier.filteredResults;

          if (results.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
                  SizedBox(height: 16),
                  Text(
                    'No results found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Try adjusting your search or filters',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  if (searchNotifier.searchHistory.isNotEmpty) ...[
                    SizedBox(height: 24),
                    Text(
                      'Recent Searches',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: searchNotifier.searchHistory.map((query) {
                        return ActionChip(
                          label: Text(query),
                          onPressed: () => searchNotifier.search(query),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          }

          return Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${results.length} results found',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    DropdownButton<SortOrder>(
                      value: searchNotifier.sortOrder,
                      underline: SizedBox(),
                      icon: Icon(Icons.sort, size: 20),
                      items: [
                        DropdownMenuItem(
                          value: SortOrder.relevance,
                          child: Text('Relevance'),
                        ),
                        DropdownMenuItem(
                          value: SortOrder.priceLowToHigh,
                          child: Text('Price: Low to High'),
                        ),
                        DropdownMenuItem(
                          value: SortOrder.priceHighToLow,
                          child: Text('Price: High to Low'),
                        ),
                        DropdownMenuItem(
                          value: SortOrder.rating,
                          child: Text('Highest Rated'),
                        ),
                        DropdownMenuItem(
                          value: SortOrder.newest,
                          child: Text('Newest'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          searchNotifier.setSortOrder(value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              if (searchNotifier.categoryIdFilter != null ||
                  searchNotifier.minPriceFilter != null ||
                  searchNotifier.maxPriceFilter != null ||
                  searchNotifier.minRatingFilter != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Text('Filters: ',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                      SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (searchNotifier.categoryIdFilter != null)
                                Chip(
                                  label: Text('Category'),
                                  deleteIcon: Icon(Icons.close, size: 16),
                                  onDeleted: () =>
                                      searchNotifier.setCategoryFilter(null),
                                ),
                              if (searchNotifier.minPriceFilter != null ||
                                  searchNotifier.maxPriceFilter != null)
                                Chip(
                                  label: Text(
                                    'Price: \$${searchNotifier.minPriceFilter?.toStringAsFixed(0) ?? '0'} - \$${searchNotifier.maxPriceFilter?.toStringAsFixed(0) ?? '∞'}',
                                  ),
                                  deleteIcon: Icon(Icons.close, size: 16),
                                  onDeleted: () =>
                                      searchNotifier.setPriceRange(null, null),
                                ),
                              if (searchNotifier.minRatingFilter != null)
                                Chip(
                                  label: Text(
                                      '${searchNotifier.minRatingFilter}★+'),
                                  deleteIcon: Icon(Icons.close, size: 16),
                                  onDeleted: () =>
                                      searchNotifier.setMinRating(null),
                                ),
                            ],
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => searchNotifier.clearFilters(),
                        child: Text('Clear All'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: GridView.builder(
                    itemCount: results.length,
                    itemBuilder: (BuildContext context, int i) {
                      final product = results[i];
                      return InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProductDetail(product: product),
                            ),
                          );
                        },
                        child: ProductCard(product: product),
                      );
                    },
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 20.0,
                      crossAxisSpacing: 20.0,
                      childAspectRatio: 3 / 4,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
