// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/favorites_notifier.dart';
import '../../../models/product.dart';

class FavoritesButton extends StatelessWidget {
  final Product product;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;

  const FavoritesButton({
    super.key,
    required this.product,
    this.size = 24,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesNotifier>(
      builder: (context, favoritesNotifier, child) {
        final isFavorite = favoritesNotifier.isFavorite(product.id!);

        return IconButton(
          onPressed: () => favoritesNotifier.toggleFavorite(product),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: animation,
                child: child,
              );
            },
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              key: ValueKey<bool>(isFavorite),
              color: isFavorite
                  ? (activeColor ?? Colors.red)
                  : (inactiveColor ?? Colors.grey.shade400),
              size: size,
            ),
          ),
          splashRadius: size,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(),
          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
        );
      },
    );
  }
}

class FavoritesButtonWithBadge extends StatelessWidget {
  final VoidCallback onPressed;

  const FavoritesButtonWithBadge({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesNotifier>(
      builder: (context, favoritesNotifier, child) {
        final count = favoritesNotifier.favoriteProducts.length;

        return Stack(
          children: [
            IconButton(
              onPressed: onPressed,
              icon: Icon(Icons.favorite_outline),
              tooltip: 'Favorites',
            ),
            if (count > 0)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    count > 99 ? '99+' : count.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
