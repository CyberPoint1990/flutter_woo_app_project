import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:woo/views/main/main_navigation_page.dart';
import 'package:woo/views/checkout/checkout_page.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WishlistViewModel>();
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "My Wishlist",
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: vm.items.isEmpty
          ? _buildEmptyWishlist(context, color)
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: vm.items.length,
              itemBuilder: (context, index) {
                final product = vm.items[index];

                return Dismissible(
                  key: Key(product.id.toString()),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) {
                    vm.remove(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${product.name} removed"),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  background: _buildDeleteBackground(),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.outline.withOpacity(0.08)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // 📸 Product Image
                            _buildProductImage(product, color),
                            const SizedBox(width: 16),

                            // 📝 Product Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "₹${product.price}",
                                    style: TextStyle(color: color.primary, fontWeight: FontWeight.w900, fontSize: 17),
                                  ),
                                ],
                              ),
                            ),

                            // ❤️ Remove Icon
                            IconButton(
                              icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                              onPressed: () => vm.remove(product),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Divider(height: 1),
                        ),
                        
                        // 🚀 ACTION BUTTONS
                        Row(
                          children: [
                            // 🛒 Add to Cart
                            Expanded(
                              child: TextButton.icon(
                                style: TextButton.styleFrom(foregroundColor: color.primary),
                                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                                label: const Text("Add to Cart", style: TextStyle(fontWeight: FontWeight.bold)),
                                onPressed: () {
                                  context.read<CartViewModel>().addToCart(product);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Added to cart"), duration: Duration(seconds: 1)),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            // ⚡ Buy Now
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: color.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () {
                                  context.read<CartViewModel>().addToCart(product);
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage()));
                                },
                                child: const Text("Buy Now", style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildProductImage(product, color) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.outline.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: product.image.isNotEmpty && product.image.startsWith("http")
            ? Image.network(product.image, fit: BoxFit.cover)
            : const Icon(Icons.image_rounded, color: Colors.grey),
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 30),
    );
  }

  Widget _buildEmptyWishlist(BuildContext context, ColorScheme color) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.favorite_border_rounded, size: 80, color: Colors.redAccent),
            ),
            const SizedBox(height: 24),
            const Text("Your Wishlist is Empty", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Text(
              "Save your favorite items here and they will stay forever.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: color.onSurface.withOpacity(0.6), height: 1.4),
            ),
            const SizedBox(height: 30),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: color.primary,
                side: BorderSide(color: color.primary, width: 2),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainNavigationPage()),
                    (route) => false,
                  );
                }
              },
              child: const Text("Start Exploring", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}