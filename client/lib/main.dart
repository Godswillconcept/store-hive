// ignore_for_file: prefer_const_constructors

import 'package:store_hive/views/components/profile/profile_page.dart';
import 'package:store_hive/views/components/favorites/favorites_page.dart';
import 'package:store_hive/views/nav-pages/cart_page.dart';
import 'package:store_hive/views/nav-pages/order_page.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:store_hive/models/cart.dart';

import 'controllers/cart_notifier.dart';
import 'controllers/category_notifier.dart';
import 'controllers/favorites_notifier.dart';
import 'controllers/order_notifier.dart';
import 'controllers/product_notifier.dart';
import 'controllers/search_notifier.dart';
import 'controllers/user_notifier.dart';
import 'core/logger.dart';
import 'models/category.dart';
import 'models/order.dart';
import 'models/product.dart';
import 'models/user.dart';
import 'services/request.dart';
import 'views/auth/login_page.dart';
import 'views/auth/signup_page.dart';
import 'views/auth/forgot_password_page.dart';
import 'views/components/notification_page.dart';
import 'views/start_page.dart';

Future main() async {
  // hive setup
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(CartAdapter());
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(CategoryAdapter());
  final userBox = await Hive.openBox<User>("userBox");
  final cartBox = await Hive.openBox<Cart>('cartBox');
  final user = userBox.get(0);

  //retrieving information from database to provider
  List<Category> categoryList = [];
  List<Product> productList = [];
  List<User> userList = [];
  List<Order> orderList = [];

  try {
    var categoryResponse = await get('categories/parents');
    final rawCategories = categoryResponse.data is Map
        ? (categoryResponse.data['data'] ?? [])
        : categoryResponse.data as List;
    for (var category in rawCategories) {
      categoryList.add(Category.fromMap(category));
    }

    var productResponse = await get('products');
    final rawProducts = productResponse.data is Map
        ? (productResponse.data['data'] ?? [])
        : productResponse.data as List;
    for (var product in rawProducts) {
      productList.add(Product.fromMap(product));
    }

    // Client app typically shouldn't fetch ALL users (security/performance)
    // If you need users list, uncomment this after adding endpoint to server
    /*
    var userResponse = await get('users');
    List<dynamic> userData = userResponse.data;
    for (var user in userData) {
      userList.add(User.fromMap(user));
    }
    */

    if (user != null) {
      final userId = user.id;
      var orderResponse = await get('orders/user/$userId');
      // The orders endpoint returns { success: true, data: [...] }
      final rawOrders = orderResponse.data is Map
          ? (orderResponse.data['data'] ?? [])
          : orderResponse.data;
      for (var order in rawOrders) {
        orderList.add(Order.fromMap(order));
      }
    }
  } catch (e) {
    AppLogger.warning('main', 'Some data could not be loaded at startup: $e');
    AppLogger.info('main', 'Falling back to empty lists for local operation.');
  }

  List<Product> cartProducts = [];
  if (cartBox.isNotEmpty) {
    final cart = cartBox.getAt(0);
    if (cart != null) {
      cartProducts = cart.products;
    }
  }

  // Open favorites box and load saved favorites
  final favoritesBox = await Hive.openBox<Product>('favoritesBox');
  final favoriteProducts = favoritesBox.values.toList();

  //
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => CategoryNotifier.all(categoryList),
        ),
        ChangeNotifierProvider(
          create: (context) => ProductNotifier.all(productList),
        ),
        ChangeNotifierProvider(
          create: (context) => UserNotifier.all(userList),
        ),
        ChangeNotifierProvider(
          create: (context) => CartNotifier.all(cartProducts),
        ),
        ChangeNotifierProvider(
          create: (context) => FavoritesNotifier()..init(),
        ),
        ChangeNotifierProvider(
          create: (context) => SearchNotifier(),
        ),
        ChangeNotifierProvider(
          create: (context) => OrderNotifier.all(orderList),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
      routes: {
        "/login": (context) {
          return const LoginPage();
        },
        "/signup": (context) {
          return const SignupPage();
        },
        "/home": (context) {
          return const StartPage();
        },
        "/profile": (context) {
          return ProfilePage();
        },
        "/orders": (context) {
          return OrderPage();
        },
        "/notifications": (context) {
          return NotificationPage();
        },
        "/forgot-password": (context) {
          return const ForgotPasswordPage();
        },
        "/cart": (context) {
          return const CartPage();
        },
        "/wishlist": (context) {
          return const FavoritesPage();
        },
      },
    );
  }
}
