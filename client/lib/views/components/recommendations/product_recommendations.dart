// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/recommendations_notifier.dart';
import '../../../models/product.dart';
import '../../utils/constant.dart';
import '../deal/product_card.dart';
import '../products/product_detail.dart';

class ProductRecommendations extends StatelessWidget {
  final Product currentProduct;
  final String? title;
  final int maxItems;

  const ProductRecommendations({
    super.key,
    required this.currentProduct,
    this.title,
    this.maxItems = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<RecommendationsNotifier>(
      builder: (context, recommendationsNotifier, child) {
        // Load recommendations if not already loaded
        if (recommendationsNotifier.relatedProducts.isEmpty &&
            !recommendationsNotifier.isLoadingRelated &&
            recommendationsNotifier.error == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            recommendationsNotifier
                .loadRelatedProducts(currentProduct.categoryId ?? 0);
          });
        }

        if (recommendationsNotifier.isLoadingRelated &&
            recommendationsNotifier.relatedProducts.isEmpty) {
          return _buildLoadingSection();
        }

        if (recommendationsNotifier.error != null &&
            recommendationsNotifier.relatedProducts.isEmpty) {
          return _buildErrorSection(context, recommendationsNotifier);
        }

        final recommendations = recommendationsNotifier.relatedProducts
            .where((p) => p.id != currentProduct.id)
            .take(maxItems)
            .toList();

        if (recommendations.isEmpty) return SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title ?? 'You May Also Like',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (recommendationsNotifier.relatedProducts.length >=
                      maxItems)
                    TextButton(
                      onPressed: () => _showAllRecommendations(context),
                      child: Text('See All'),
                    ),
                ],
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: recommendations.length,
                itemBuilder: (context, index) {
                  final product = recommendations[index];
                  return Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 180,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProductDetail(product: product),
                            ),
                          );
                        },
                        child: ProductCard(product: product),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            title ?? 'You May Also Like',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(right: 16),
                child: Container(
                  width: 180,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildErrorSection(
      BuildContext context, RecommendationsNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            title ?? 'You May Also Like',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 16),
        Container(
          height: 100,
          margin: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.grey.shade400),
              SizedBox(width: 8),
              Text(
                'Failed to load recommendations',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              TextButton(
                onPressed: () => notifier.refresh(),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAllRecommendations(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Consumer<RecommendationsNotifier>(
            builder: (context, notifier, child) {
              return Container(
                decoration: BoxDecoration(
                  color: bodyBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    // Handle bar
                    Container(
                      margin: EdgeInsets.only(top: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    // Header
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recommended For You',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                    // Grid
                    Expanded(
                      child: GridView.builder(
                        controller: scrollController,
                        padding: EdgeInsets.all(20),
                        itemCount: notifier.relatedProducts.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 3 / 4,
                        ),
                        itemBuilder: (context, index) {
                          final product = notifier.relatedProducts[index];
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
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Widget for showing recently viewed products
class RecentlyViewedProducts extends StatelessWidget {
  final int maxItems;

  const RecentlyViewedProducts({
    super.key,
    this.maxItems = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<RecommendationsNotifier>(
      builder: (context, recommendationsNotifier, child) {
        final recentlyViewed =
            recommendationsNotifier.recentlyViewed.take(maxItems).toList();

        if (recentlyViewed.isEmpty) return SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recently Viewed',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        recommendationsNotifier.clearRecentlyViewed(),
                    child: Text('Clear'),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: recentlyViewed.length,
                itemBuilder: (context, index) {
                  final product = recentlyViewed[index];
                  return Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 140,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProductDetail(product: product),
                            ),
                          );
                        },
                        child: ProductCard(
                          product: product,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
