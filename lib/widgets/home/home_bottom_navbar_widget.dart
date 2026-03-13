import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:woo/viewmodels/wishlist_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';

class HomeBottomNavbarWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNavbarWidget({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.bottomNavigationBarTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Consumer2<CartViewModel, WishlistViewModel>(
          builder: (context, cartVM, wishlistVM, _) {
            // 🔥 Reset protection: Agar user logout hai toh 0 dikhao
            final int cartCount = cartVM.cartItems.isEmpty ? 0 : cartVM.totalQuantity;
            final int wishlistCount = wishlistVM.items.length;

            return BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: onTap,
              type: BottomNavigationBarType.fixed,
              showUnselectedLabels: true,
              selectedFontSize: 12,
              unselectedFontSize: 11,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: "Home",
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined),
                  activeIcon: Icon(Icons.grid_view),
                  label: "Categories",
                ),

                /// 🛒 CART BADGE
                BottomNavigationBarItem(
                  icon: _buildBadgeIcon(
                    icon: Icons.shopping_cart_outlined,
                    count: cartCount,
                    theme: theme,
                  ),
                  activeIcon: _buildBadgeIcon(
                    icon: Icons.shopping_cart,
                    count: cartCount,
                    theme: theme,
                  ),
                  label: "Cart",
                ),

                /// ❤️ WISHLIST BADGE
                BottomNavigationBarItem(
                  icon: _buildBadgeIcon(
                    icon: Icons.favorite_border,
                    count: wishlistCount,
                    theme: theme,
                  ),
                  activeIcon: _buildBadgeIcon(
                    icon: Icons.favorite,
                    count: wishlistCount,
                    theme: theme,
                  ),
                  label: "Wishlist",
                ),

                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: "Profile",
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBadgeIcon({
    required IconData icon,
    required int count,
    required ThemeData theme,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: -8,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5), // Premium White Border
              ),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              child: Center(
                child: Text(
                  count > 9 ? "9+" : count.toString(), // 9 se upar 9+ dikhana better lagta hai tab bar mein
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }
}