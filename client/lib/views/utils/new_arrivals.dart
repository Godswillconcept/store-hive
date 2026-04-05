// ignore_for_file: prefer_const_constructors, must_be_immutable

import 'package:store_hive/views/utils/constant.dart';
import 'package:flutter/material.dart';
import '../../core/api_config.dart';
import '../../models/product.dart';
import '../../services/api/product_api_service.dart';
import '../../core/logger.dart';

class NewArrivals extends StatefulWidget {
  const NewArrivals({
    super.key,
  });

  @override
  State<NewArrivals> createState() => _NewArrivalsState();
}

class _NewArrivalsState extends State<NewArrivals> {
  List<Product> productList = [];
  bool loading = true;
  String? error;
  final ScrollController _scrollController = ScrollController();
  bool _showLeftArrow = false;
  bool _showRightArrow = true;

  @override
  void initState() {
    super.initState();
    _fetchLatestProducts();

    _scrollController.addListener(() {
      setState(() {
        _showLeftArrow = _scrollController.offset > 20;
        _showRightArrow = _scrollController.offset <
            _scrollController.position.maxScrollExtent - 20;
      });
    });
  }

  Future<void> _fetchLatestProducts() async {
    AppLogger.info('NewArrivals', 'Fetching latest products');

    try {
      final response = await ProductApiService.getLatestProducts();
      if (response.success && response.data != null) {
        setState(() {
          loading = false;
          productList = response.data!;
          error = null;
          AppLogger.success(
              'NewArrivals', 'Loaded ${productList.length} products');
        });
      } else {
        setState(() {
          loading = false;
          error = response.error ?? 'Failed to load products';
          AppLogger.error(
              'NewArrivals', 'Failed to fetch products: ${response.error}');
        });
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = 'Failed to load products';
        AppLogger.error('NewArrivals', 'Failed to fetch products: $e');
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Method to scroll left
  void _scrollLeft() {
    final currentPosition = _scrollController.offset;
    final scrollAmount = 150.0; // Adjust this value as needed

    _scrollController.animateTo(
      currentPosition - scrollAmount,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // Method to scroll right
  void _scrollRight() {
    final currentPosition = _scrollController.offset;
    final scrollAmount = 150.0; // Adjust this value as needed

    _scrollController.animateTo(
      currentPosition + scrollAmount,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 180,
          margin: EdgeInsets.symmetric(vertical: 10),
          child: loading
              ? Center(
                  child: error != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, color: Colors.red),
                            SizedBox(height: 8),
                            Text(
                              error!,
                              style: TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        )
                      : CircularProgressIndicator(
                          color: Colors.black,
                        ),
                )
              : SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: BouncingScrollPhysics(),
                  child: Row(
                    children: List.generate(
                      productList.length > 5 ? 5 : productList.length,
                      (i) {
                        final product = productList[i];
                        return Padding(
                          padding: EdgeInsets.only(
                            left: i == 0 ? 16 : 8,
                            right: i == 4 ? 16 : 8,
                          ),
                          child: ProductCard(product: product),
                        );
                      },
                    ),
                  ),
                ),
        ),
        if (_showLeftArrow && !loading)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: _scrollLeft,
              child: _buildDirectionIndicator(
                  Icons.arrow_back_ios_rounded, Colors.black54),
            ),
          ),
        if (_showRightArrow && !loading)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: _scrollRight,
              child: _buildDirectionIndicator(
                  Icons.arrow_forward_ios_rounded, Colors.black54),
            ),
          ),
      ],
    );
  }

  Widget _buildDirectionIndicator(IconData icon, Color color) {
    return Container(
      width: 30,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.8),
            Colors.white.withValues(alpha: 0.0),
          ],
          begin: icon == Icons.arrow_back_ios_rounded
              ? Alignment.centerLeft
              : Alignment.centerRight,
          end: icon == Icons.arrow_back_ios_rounded
              ? Alignment.centerRight
              : Alignment.centerLeft,
        ),
      ),
      child: Center(
        child: Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 16,
            color: color,
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Container(
        width: 140,
        height: 160,
        decoration: BoxDecoration(
          color: bodyBg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              spreadRadius: 1,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  color: Colors.grey[200],
                  image: product.image != null && product.image!.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(
                            product.image!.startsWith('http')
                                ? product.image!
                                : ApiConfig.clientBaseUrl + product.image!,
                          ),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: product.image == null || product.image!.isEmpty
                    ? Icon(Icons.image_not_supported_outlined,
                        color: Colors.grey, size: 40)
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    '\$${product.price}',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
