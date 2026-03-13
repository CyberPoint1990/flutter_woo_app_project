import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/product_viewmodel.dart';

class CategoryProductsPage extends StatefulWidget {

  final int categoryId;
  final String categoryName;

  const CategoryProductsPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryProductsPage> createState() =>
      _CategoryProductsPageState();
}

class _CategoryProductsPageState
    extends State<CategoryProductsPage> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<ProductViewModel>()
            .loadProductsByCategory(widget.categoryId));
  }

  @override
  Widget build(BuildContext context) {

    final vm = context.watch<ProductViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: vm.products.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {

                final product = vm.products[index];

                return Column(
                  children: [
                    Expanded(
                      child: Image.network(product.image),
                    ),
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text("₹ ${product.price}"),
                  ],
                );
              },
            ),
    );
  }
}