import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🔥 Required for SystemNavigator
import '../../widgets/home/home_bottom_navbar_widget.dart';
import '../home/home_page.dart';
import '../categories/categories_page.dart';
import '../cart/cart_page.dart';
import '../wishlist/wishlist_page.dart';
import '../profile/profile_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;
  DateTime? _lastBackPressed;

  final List<Widget> _pages = [
    const HomePage(),
    const CategoriesPage(),
    const CartPage(),
    const WishlistPage(),
    const ProfilePage(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 🔥 Replaced WillPopScope with PopScope (Modern Flutter Standard)
    return PopScope(
      canPop: false, // Prevents the app from exiting immediately
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        // 1. Agar user kisi aur tab par hai, toh pehle Home (0) par le jao
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
          return;
        }

        // 2. Double-tap exit logic
        final now = DateTime.now();
        final isWarningCondition = _lastBackPressed == null || 
            now.difference(_lastBackPressed!) > const Duration(seconds: 2);

        if (isWarningCondition) {
          _lastBackPressed = now;

          // Premium SnackBar for Exit Warning
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                "Press back again to exit",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              backgroundColor: Colors.black87,
              duration: const Duration(seconds: 2),
              margin: const EdgeInsets.symmetric(horizontal: 60, vertical: 30),
            ),
          );
          return;
        }

        // 3. Agar 2 second ke andar dobara press kiya, toh safely exit app
        SystemNavigator.pop(); 
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: HomeBottomNavbarWidget(
          currentIndex: _currentIndex,
          onTap: _onNavTap,
        ),
      ),
    );
  }
}