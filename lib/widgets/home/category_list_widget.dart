import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/product_viewmodel.dart';

class CategoryListWidget extends StatefulWidget {
  const CategoryListWidget({super.key});

  @override
  State<CategoryListWidget> createState() =>
      _CategoryListWidgetState();
}

class _CategoryListWidgetState
    extends State<CategoryListWidget> {

  @override
void initState() {
  super.initState();

  Future.microtask(() {
    final categoryVM = context.read<CategoryViewModel>();
    final productVM = context.read<ProductViewModel>();

    categoryVM.loadCategories(
      productViewModel: productVM,
    );
  });
}

  @override
  Widget build(BuildContext context) {

    final categoryVM = context.watch<CategoryViewModel>();
    final productVM = context.watch<ProductViewModel>();
    final theme = Theme.of(context);

   if (categoryVM.isLoading) {
  return SizedBox(
    height: 130,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (_, __) {
        return Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Column(
            children: [
              Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(
                  width: 60,
                  height: 10,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

    if (categoryVM.categories.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(child: Text("No categories found")),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categoryVM.categories.length,
        itemBuilder: (context, index) {

          final category = categoryVM.categories[index];
          final isSelected =
              productVM.selectedCategoryId == category.id;

          return GestureDetector(
            onTap: () {
              context
                  .read<ProductViewModel>()
                  .loadProductsByCategory(category.id);
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [

                  // Category Circle
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 35,
                      backgroundColor:
                          theme.colorScheme.primary.withOpacity(0.1),
                      backgroundImage:
                          category.image.isNotEmpty
                              ? NetworkImage(category.image)
                              : null,
                      child: category.image.isEmpty
                          ? Icon(
                              Icons.category,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 6),

                  SizedBox(
                    width: 75,
                    child: Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}