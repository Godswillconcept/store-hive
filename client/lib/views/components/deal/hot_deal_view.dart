// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:store_hive/views/utils/constant.dart';

import '../products/product_detail.dart';
import '/controllers/product_notifier.dart';
import 'product_card.dart';

class HotDealView extends StatelessWidget {
  const HotDealView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(Icons.arrow_back_ios),
        ),
        elevation: 0,
        backgroundColor: appBarBg,
        centerTitle: true,
        title: Text(
          "Hot Deals",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: Consumer<ProductNotifier>(
        builder: (context, productNotifier, child) {
          final products = productNotifier.productList;
          
          if (products.isEmpty) {
            return Center(
              child: Text(
                "No deals available at the moment.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return Container(
            margin: const EdgeInsets.all(10.0),
            child: SingleChildScrollView(
              child: GridView.builder(
                itemCount: products.length,
                itemBuilder: (BuildContext context, int i) {
                  final product = products[i];
                  return InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return ProductDetail(
                              product: product,
                            );
                          },
                        ),
                      );
                    },
                    child: ProductCard(
                      product: product,
                    ),
                  );
                },
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 20.0,
                  crossAxisSpacing: 20.0,
                  childAspectRatio: 3 / 4,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

