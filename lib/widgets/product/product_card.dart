import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../views/product/product_detail_page.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final String heroPrefix; // 👈 important for avoiding duplicate hero

  const ProductCard({
    super.key,
    required this.product,
    this.heroPrefix = "grid", // default prefix
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final heroTag = "${heroPrefix}_${product.id}";

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsPage(
                product: product,
                heroTag: heroTag, // 👈 pass same tag
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: theme.colorScheme.surface,
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔥 HERO IMAGE (SAFE)
              Expanded(
                child: Hero(
                  tag: heroTag,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    child: product.image.isNotEmpty
                        ? Image.network(
                            product.image,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, __, ___) =>
                                _placeholder(theme),
                          )
                        : _placeholder(theme),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "₹${product.price}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      color: theme.colorScheme.primary.withOpacity(0.05),
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 40),
      ),
    );
  }
}