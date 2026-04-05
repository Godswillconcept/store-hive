// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:hive/hive.dart';

import 'product.dart';

part 'cart.g.dart';

@HiveType(typeId: 1)
class Cart {
  @HiveField(0)
  int? id;
  @HiveField(1)
  final List<Product> products;
  @HiveField(2)
  double get total => products.fold<double>(
        0.0,
        (previousValue, product) {
          return previousValue +
              (double.parse(product.price) * (product.quantity ?? 1));
        },
      );

  Cart({
    this.id,
    required this.products,
  });

  /// Factory constructor for creating Cart from API response map
  factory Cart.fromMap(Map<String, dynamic> map) {
    return Cart(
      id: map['id'] != null ? map['id'] as int : null,
      products: map['products'] != null
          ? (map['products'] as List)
              .map((e) => Product.fromMap(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  /// Convert Cart to map for API requests
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'products': products.map((p) => p.toMap()).toList(),
    };
  }
}
