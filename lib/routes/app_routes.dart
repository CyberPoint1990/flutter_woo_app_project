import 'package:flutter/material.dart';

// Import your pages here
import '../views/auth/login_page.dart';
import '../views/profile/profile_page.dart';
import '../views/cart/cart_page.dart';
import '../views/checkout/checkout_page.dart';
import '../views/address/address_list_page.dart';
import '../views/address/add_address_page.dart';
import '../views/orders/order_history_page.dart';

class AppRoutes {
  // 🔥 Define Route Names as Constants
  static const String home = '/'; // Assume you have a BottomNav/Home page
  static const String login = '/login';
  static const String profile = '/profile';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String addressList = '/addresses';
  static const String addAddress = '/add-address';
  static const String orderHistory = '/orders';

  // 🔥 Generate Routes with Pro Transitions
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _fadeRoute(const LoginPage(), settings);
      
      case profile:
        return _slideRoute(const ProfilePage(), settings);
      
      case cart:
        return _slideRoute(const CartPage(), settings);
      
      case checkout:
        return _slideRoute(const CheckoutPage(), settings);
      
      case addressList:
        return _slideRoute(const AddressListPage(), settings);
      
      case addAddress:
        return _slideRoute(const AddAddressPage(), settings);
      
      case orderHistory:
        return _slideRoute(const OrderHistoryPage(), settings);

      // Default Fallback Route (404 Page)
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text("Error")),
            body: Center(
              child: Text(
                "No route defined for ${settings.name}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
    }
  }

  /// ================= 🌟 CUSTOM TRANSITIONS =================

  // Slide from Right to Left (iOS Style Premium Feel)
  static PageRouteBuilder _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutQuart;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    );
  }

  // Soft Fade Transition (Good for Login/Auth screens)
  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }
}