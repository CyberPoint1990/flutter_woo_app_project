import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import 'product_viewmodel.dart';

class CategoryViewModel extends ChangeNotifier {

  final CategoryRepository _repository = CategoryRepository();

  List<CategoryModel> categories = [];
  bool isLoading = false;

  Future<void> loadCategories({
    ProductViewModel? productViewModel,
  }) async {

    isLoading = true;
    notifyListeners();

    try {

      categories = await _repository.fetchCategories();

      // 🔥 Auto load first category products
      if (categories.isNotEmpty && productViewModel != null) {
        await productViewModel
            .loadProductsByCategory(categories.first.id);
      }

    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
    notifyListeners();
  }
}