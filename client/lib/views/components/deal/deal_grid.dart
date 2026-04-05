// ignore_for_file: prefer_const_constructors, must_be_immutable

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../products/product_detail.dart';
import '/controllers/product_notifier.dart';
import 'product_card.dart';

class DealGrid extends StatelessWidget {
  const DealGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductNotifier>(
      builder: (context, productNotifier, child) {
        final products = productNotifier.productList;
        final count = products.length > 4 ? 4 : products.length;

        if (products.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'No deals available right now.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return GridView.builder(
          itemCount: count,
          itemBuilder: (BuildContext context, int i) {
            final product = products[i];
            return InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ProductDetail(product: product),
                  ),
                );
              },
              child: ProductCard(product: product),
            );
          },
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10.0,
            crossAxisSpacing: 10.0,
            childAspectRatio: 3 / 4,
          ),
        );
      },
    );
  }
}

