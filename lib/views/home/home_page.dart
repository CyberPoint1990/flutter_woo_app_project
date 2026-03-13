import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/product_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart'; // Add for cart logic
import '../../viewmodels/wishlist_viewmodel.dart'; // Add for wishlist logic

import '../../widgets/home/home_appbar_widget.dart';
import '../../widgets/home/search_bar_widget.dart';
import '../../widgets/home/banner_widget.dart';
import '../../widgets/home/section_header_widget.dart';
import '../../widgets/home/category_list_widget.dart';
import '../../widgets/home/product_grid_widget.dart';

import '../auth/login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  /// 🔥 Pro Refresh Logic: Sabhi user-specific data ko reload karna
  Future<void> _refresh(BuildContext context) async {
    final categoryVM = context.read<CategoryViewModel>();
    final productVM = context.read<ProductViewModel>();
    final cartVM = context.read<CartViewModel>();
    final wishlistVM = context.read<WishlistViewModel>();

    // Refresh Categories & Products
    await categoryVM.loadCategories(productViewModel: productVM);
    
    // 🔥 Ensure user-specific local data is synced on pull-to-refresh
    await cartVM.loadCart();
    await wishlistVM.loadWishlist();
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // Uses AppColors.background

      /// 🔥 Header with Improved Logout Logic
      appBar: HomeAppBarWidget(
        onLogout: () async {
          // Pass context to logout to clear Cart and Wishlist memory
          await authVM.logout(context);

          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          }
        },
      ),

      body: RefreshIndicator(
        onRefresh: () => _refresh(context),
        color: theme.colorScheme.primary, // Brand deep orange
        child: const SingleChildScrollView(
          physics: BouncingScrollPhysics(), // Premium iOS style scroll
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchBarWidget(),
              BannerWidget(),

              SectionHeaderWidget(title: "Categories"),
              CategoryListWidget(),

              SectionHeaderWidget(title: "Products"),
              ProductGridWidget(),

              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}