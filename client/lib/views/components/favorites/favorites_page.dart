// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/favorites_notifier.dart';
import '../../utils/constant.dart';
import '../deal/product_card.dart';
import '../products/product_detail.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bodyBg,
      appBar: AppBar(
        title: Text('My Favorites'),
        backgroundColor: appBarBg,
        actions: [
          Consumer<FavoritesNotifier>(
            builder: (context, favoritesNotifier, child) {
              if (favoritesNotifier.favoriteProducts.isEmpty) return SizedBox();
              return TextButton.icon(
                onPressed: () =>
                    _showClearAllDialog(context, favoritesNotifier),
                icon: Icon(Icons.delete_outline, color: Colors.white),
                label: Text(
                  'Clear All',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<FavoritesNotifier>(
        builder: (context, favoritesNotifier, child) {
          if (favoritesNotifier.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (favoritesNotifier.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64, color: Colors.red.shade300),
                  SizedBox(height: 16),
                  Text(
                    'Something went wrong',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    favoritesNotifier.error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => favoritesNotifier.refresh(),
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final favorites = favoritesNotifier.favoriteProducts;

          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Your favorites list is empty',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap the heart icon on products to add them here',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.shopping_bag_outlined),
                    label: Text('Start Shopping'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appBarBg,
                      foregroundColor: Colors.white,
                      padding:
                          EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Favorites count
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${favorites.length} ${favorites.length == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _showAddAllToCartDialog(context, favoritesNotifier),
                      icon: Icon(Icons.shopping_cart_outlined, size: 18),
                      label: Text('Add All to Cart'),
                    ),
                  ],
                ),
              ),
              // Favorites grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: GridView.builder(
                    itemCount: favorites.length,
                    itemBuilder: (BuildContext context, int index) {
                      final product = favorites[index];
                      return Stack(
                        children: [
                          InkWell(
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
                          // Remove button
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                onPressed: () => favoritesNotifier
                                    .removeFromFavorites(product.id!),
                                icon: Icon(Icons.close, size: 18),
                                color: Colors.red,
                                tooltip: 'Remove from favorites',
                                constraints: BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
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

  void _showClearAllDialog(BuildContext context, FavoritesNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Favorites?'),
        content: Text('This will remove all items from your favorites list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              notifier.clearFavorites();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _showAddAllToCartDialog(
      BuildContext context, FavoritesNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add All to Cart?'),
        content: Text(
            'This will add all ${notifier.favoriteProducts.length} items to your cart and remove them from favorites.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Add all to cart logic here
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Added ${notifier.favoriteProducts.length} items to cart'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: appBarBg,
              foregroundColor: Colors.white,
            ),
            child: Text('Add All'),
          ),
        ],
      ),
    );
  }
}
