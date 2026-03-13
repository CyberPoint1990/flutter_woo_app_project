import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// ViewModels
import 'package:woo/viewmodels/order_viewmodel.dart';
import 'package:woo/viewmodels/wishlist_viewmodel.dart';
import 'package:woo/viewmodels/address_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/category_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';

// Core & Routes
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart'; // Make sure this path matches where you saved app_routes.dart

// Views
import 'views/splash/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  /// 📦 OPEN ALL REQUIRED BOXES
  await Hive.openBox('cartBox');
  await Hive.openBox('wishlistBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        /// 🔐 AUTH
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(),
        ),

        /// 📂 CATEGORY
        ChangeNotifierProvider(
          create: (_) => CategoryViewModel(),
        ),

        /// 📦 PRODUCT
        ChangeNotifierProvider(
          create: (_) => ProductViewModel(),
        ),

        /// 🛒 CART
        ChangeNotifierProvider(
          create: (_) {
            final cartVM = CartViewModel();
            cartVM.loadCart();
            return cartVM;
          },
        ),

        /// ❤️ WISHLIST
        ChangeNotifierProvider(
          create: (_) => WishlistViewModel(),
        ),

        /// 📦 ORDERS
        ChangeNotifierProvider(
          create: (_) => OrderViewModel(),
        ),

        /// 📍 ADDRESS
        ChangeNotifierProvider(
          create: (_) => AddressViewModel(),
        ),
      ],
      child: MaterialApp(
        title: 'Woo App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // 🔥 Initial Screen
        home: const SplashPage(),

        // 🔥 Centralized Route Generator for Premium Transitions
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}