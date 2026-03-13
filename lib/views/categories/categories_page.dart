import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:woo/widgets/product/product_card.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/product_viewmodel.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final categoryVM = context.read<CategoryViewModel>();
      await categoryVM.loadCategories();
      if (categoryVM.categories.isNotEmpty) {
        if (mounted) {
          context.read<ProductViewModel>().loadProductsByCategory(
            categoryVM.categories.first.id,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoryVM = context.watch<CategoryViewModel>();
    final productVM = context.watch<ProductViewModel>();
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    if (categoryVM.isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Center(child: CircularProgressIndicator(color: color.primary)),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "All Categories",
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 MODERN LEFT SIDEBAR
          Container(
            width: 95,
            decoration: BoxDecoration(
              color: color.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(3, 0),
                ),
              ],
            ),
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: categoryVM.categories.length,
              itemBuilder: (context, index) {
                final category = categoryVM.categories[index];
                final isSelected = index == selectedIndex;

                return GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = index);
                    context.read<ProductViewModel>().loadProductsByCategory(
                      category.id,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.primary.withOpacity(0.08)
                          : Colors.transparent,
                      border: Border(
                        left: BorderSide(
                          color: isSelected
                              ? color.primary
                              : Colors.transparent,
                          width: 4,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Category Image Avatar
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 55,
                          width: 55,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: color.primary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 5,
                                    ),
                                  ],
                            border: Border.all(
                              color: isSelected
                                  ? color.primary.withOpacity(0.5)
                                  : Colors.grey.shade200,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: category.image.isNotEmpty
                                ? Image.network(
                                    category.image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _iconPlaceholder(color),
                                  )
                                : _iconPlaceholder(color),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Category Name
                        Text(
                          category.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.2,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: isSelected
                                ? color.primary
                                : color.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 🔥 RIGHT SECTION (Products & Filters)
          Expanded(
            child: Column(
              children: [
                // Modern Filter & Sort Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: color.surface,
                    border: Border(
                      bottom: BorderSide(color: color.outline.withOpacity(0.1)),
                    ),
                  ),
                  child: Row(
                    children: [
                      _modernActionBtn(
                        context,
                        icon: Icons.swap_vert_rounded,
                        label: "Sort",
                        onTap: () => _showSortBottomSheet(context),
                      ),
                      const SizedBox(width: 12),
                      _modernActionBtn(
                        context,
                        icon: Icons.tune_rounded,
                        label: "Filter",
                        isActive: productVM
                            .onSaleOnly, // Highlight if filter is active
                        onTap: () => _showFilterBottomSheet(context),
                      ),
                    ],
                  ),
                ),

                // Products Grid
                Expanded(
                  child: productVM.isLoading
                      ? _buildGridShimmer()
                      : productVM.products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 60,
                                color: color.outline.withOpacity(0.4),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "No products found",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: color.onSurface.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(
                            left: 12,
                            right: 12,
                            top: 12,
                            bottom: 40,
                          ),
                          itemCount: productVM.products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio:
                                    0.68, // Adjusted for better product card look
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemBuilder: (context, index) =>
                              ProductCard(product: productVM.products[index]),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🌟 Modern Pill-Shaped Buttons for Sort/Filter
  Widget _modernActionBtn(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    final color = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: isActive ? color.primary.withOpacity(0.1) : color.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              border: Border.all(
                color: isActive
                    ? color.primary
                    : color.outline.withOpacity(0.2),
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isActive
                      ? color.primary
                      : color.onSurface.withOpacity(0.8),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isActive
                        ? color.primary
                        : color.onSurface.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconPlaceholder(ColorScheme color) {
    return Icon(
      Icons.category_rounded,
      size: 24,
      color: color.primary.withOpacity(0.5),
    );
  }

  /// ================= 🗂️ SORT SHEET =================
  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Consumer<ProductViewModel>(
        builder: (context, vm, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      "Sort Products By",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  _sortTile(
                    context,
                    vm,
                    "Latest Arrivals",
                    "latest",
                    Icons.auto_awesome_rounded,
                  ),
                  _sortTile(
                    context,
                    vm,
                    "Price: Low to High",
                    "low_high",
                    Icons.trending_up_rounded,
                  ),
                  _sortTile(
                    context,
                    vm,
                    "Price: High to Low",
                    "high_low",
                    Icons.trending_down_rounded,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sortTile(
    BuildContext context,
    ProductViewModel vm,
    String title,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    final selected = vm.sortType == value;
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withOpacity(0.7);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.1) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.w600,
          color: color,
          fontSize: 15,
        ),
      ),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: color, size: 22)
          : null,
      onTap: () {
        vm.setSort(value);
        Navigator.pop(context);
      },
    );
  }

  /// ================= 🎛️ FILTER SHEET =================
  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Consumer<ProductViewModel>(
        builder: (context, vm, _) {
          final theme = Theme.of(context);
          final color = theme.colorScheme;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              12,
              24,
              MediaQuery.of(context).viewInsets.bottom + 30,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Filter Options",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 24),

                // Sale Toggle
                Container(
                  decoration: BoxDecoration(
                    color: vm.onSaleOnly
                        ? color.primary.withOpacity(0.05)
                        : color.surface,
                    border: Border.all(
                      color: vm.onSaleOnly
                          ? color.primary
                          : color.outline.withOpacity(0.2),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SwitchListTile.adaptive(
                    value: vm.onSaleOnly,
                    onChanged: vm.toggleOnSale,
                    activeColor: color.primary,
                    title: const Text(
                      "On Sale Only",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    secondary: Icon(
                      Icons.local_offer_rounded,
                      color: vm.onSaleOnly ? color.primary : Colors.grey,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Price Range Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Price Range",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "₹${vm.currentRange.start.toInt()} - ₹${vm.currentRange.end.toInt()}",
                        style: TextStyle(
                          color: color.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Slider
                RangeSlider(
                  min: vm.minPrice,
                  max: vm.maxPrice,
                  values: vm.currentRange,
                  activeColor: color.primary,
                  inactiveColor: color.primary.withOpacity(0.2),
                  onChanged: vm.setPriceRange,
                ),

                const SizedBox(height: 40),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(
                            color: color.outline.withOpacity(0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          vm.resetFilters();
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Reset",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Apply Filters",
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🌟 Realistic Product Grid Shimmer
  Widget _buildGridShimmer() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
      itemCount: 8,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (_, __) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.white,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Shimmer Area
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                  ),
                ),
                // Text Shimmer Area
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 12,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 12,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          height: 16,
                          width: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
