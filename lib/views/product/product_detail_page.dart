import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Recommendation
import '../../models/product_model.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../checkout/checkout_page.dart';

class ProductDetailsPage extends StatefulWidget {
  final ProductModel product;
  final String heroTag;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.heroTag,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final color = theme.colorScheme;

    // Pricing Calculations
    final double regular = double.tryParse(product.regularPrice) ?? 0;
    final double sale = double.tryParse(product.price) ?? 0;
    final int discount = regular > 0 ? (((regular - sale) / regular) * 100).round() : 0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Product Details", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // 🔥 WISHLIST TOGGLE (Optimized with Consumer)
          Consumer<WishlistViewModel>(
            builder: (context, wishlistVM, _) {
              // Ensure this matches your ViewModel method name (isExist or isInWishlist)
              final isWishlisted = wishlistVM.items.any((p) => p.id == product.id);
              return IconButton(
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                  color: isWishlisted ? Colors.red : null,
                ),
                onPressed: () => wishlistVM.toggle(product),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔥 HERO IMAGE SECTION
                _buildHeroImage(size, product, discount),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PRODUCT NAME
                      Text(
                        product.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800, 
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // PRICING SECTION
                      _buildPricing(color, sale, regular),

                      const SizedBox(height: 25),

                      /// QUANTITY SELECTOR
                      _buildQuantityContainer(color),

                      const Divider(height: 50, thickness: 1),

                      /// DESCRIPTION (HTML)
                      const Text(
                        "About Product",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),

                      Html(
                        data: product.shortDescription.isNotEmpty 
                            ? product.shortDescription 
                            : product.description,
                        style: {
                          "body": Style(
                            fontSize: FontSize(15),
                            lineHeight: LineHeight(1.6),
                            margin: Margins.zero,
                            color: Colors.black87,
                          ),
                        },
                      ),

                      const SizedBox(height: 140), // Space for bottom bar
                    ],
                  ),
                ),
              ],
            ),
          ),

          /// 🔥 STICKY BOTTOM ACTION BAR
          _buildBottomBar(context, product, color),
        ],
      ),
    );
  }

  Widget _buildHeroImage(Size size, ProductModel product, int discount) {
    return Stack(
      children: [
        Hero(
          tag: widget.heroTag,
          child: Container(
            height: size.height * 0.42,
            width: double.infinity,
            decoration: const BoxDecoration(color: Colors.white),
            child: product.image.isNotEmpty && product.image.startsWith("http")
                ? CachedNetworkImage(
                    imageUrl: product.image,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                  )
                : const Icon(Icons.image, size: 80, color: Colors.grey),
          ),
        ),
        if (discount > 0)
          Positioned(
            left: 20,
            bottom: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                "$discount% OFF",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPricing(ColorScheme color, double sale, double regular) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          "₹$sale",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color.primary),
        ),
        const SizedBox(width: 12),
        if (regular > sale)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              "₹$regular",
              style: const TextStyle(
                decoration: TextDecoration.lineThrough,
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildQuantityContainer(ColorScheme color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Quantity", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          _buildQtySelector(color),
        ],
      ),
    );
  }

  Widget _buildQtySelector(ColorScheme color) {
    return Row(
      children: [
        _qtyBtn(Icons.remove, () {
          if (quantity > 1) setState(() => quantity--);
        }, color),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            quantity.toString(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ),
        _qtyBtn(Icons.add, () => setState(() => quantity++), color),
      ],
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap, ColorScheme color) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, ProductModel product, ColorScheme color) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08), 
              blurRadius: 20, 
              offset: const Offset(0, -5),
            )
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 55,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: color.primary, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () {
                    final cartVM = context.read<CartViewModel>();
                    for (int i = 0; i < quantity; i++) {
                      cartVM.addToCart(product);
                    }
                    _showSnackBar(context, "${product.name} added to cart");
                  },
                  child: const Text("ADD TO CART", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    final cartVM = context.read<CartViewModel>();
                    for (int i = 0; i < quantity; i++) {
                      cartVM.addToCart(product);
                    }
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage()));
                  },
                  child: const Text("BUY NOW", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar(); // Purana SnackBar hatao
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Colors.black87,
      ),
    );
  }
}