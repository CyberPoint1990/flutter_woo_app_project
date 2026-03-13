import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';

class ProductViewModel extends ChangeNotifier {

  final ProductRepository _repository = ProductRepository();

  /// 🔥 UI List (Filtered + Sorted)
  List<ProductModel> products = [];

  /// 🔥 Original API Data
  List<ProductModel> _allProducts = [];

  bool isLoading = false;
  String? errorMessage;
  int? selectedCategoryId;

  /// 🔥 SORT + SALE FILTER
  String _sortType = "latest";
  bool _onSaleOnly = false;

  /// 🔥 PRICE FILTER
  double _minPrice = 0;
  double _maxPrice = 10000;
  RangeValues _currentRange = const RangeValues(0, 10000);

  String get sortType => _sortType;
  bool get onSaleOnly => _onSaleOnly;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;
  RangeValues get currentRange => _currentRange;

  /// 🔥 LOAD PRODUCTS
  Future<void> loadProductsByCategory(int categoryId) async {

    if (selectedCategoryId == categoryId && _allProducts.isNotEmpty) {
      return;
    }

    selectedCategoryId = categoryId;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {

      products = [];
      _allProducts = [];
      notifyListeners();

      final result =
          await _repository.fetchProductsByCategory(categoryId);

      _allProducts = result;

      /// 🔥 DYNAMIC MIN MAX PRICE CALCULATION
      if (_allProducts.isNotEmpty) {
        final prices = _allProducts
            .map((p) => double.tryParse(p.price) ?? 0)
            .toList();

        _minPrice = prices.reduce((a, b) => a < b ? a : b);
        _maxPrice = prices.reduce((a, b) => a > b ? a : b);

        _currentRange = RangeValues(_minPrice, _maxPrice);
      } else {
        _minPrice = 0;
        _maxPrice = 10000;
        _currentRange = const RangeValues(0, 10000);
      }

      _applyFilters();

    } catch (e) {
      errorMessage = "Failed to load products";
      debugPrint(e.toString());
    }

    isLoading = false;
    notifyListeners();
  }

  /// 🔥 SET SORT
  void setSort(String type) {
    _sortType = type;
    _applyFilters();
    notifyListeners();
  }

  /// 🔥 TOGGLE SALE FILTER
  void toggleOnSale(bool value) {
    _onSaleOnly = value;
    _applyFilters();
    notifyListeners();
  }

  /// 🔥 SET PRICE RANGE
  void setPriceRange(RangeValues values) {
    _currentRange = values;
    _applyFilters();
    notifyListeners();
  }

  /// 🔥 APPLY ALL FILTERS + SORT
  void _applyFilters() {

    List<ProductModel> temp = List.from(_allProducts);

    /// 🔥 PRICE FILTER
    temp = temp.where((p) {
      final price = double.tryParse(p.price) ?? 0;
      return price >= _currentRange.start &&
             price <= _currentRange.end;
    }).toList();

    /// 🔥 SALE FILTER
    if (_onSaleOnly) {
      temp = temp.where((p) {
        final regular = double.tryParse(p.regularPrice) ?? 0;
        final sale = double.tryParse(p.price) ?? 0;
        return regular > sale;
      }).toList();
    }

    /// 🔥 SORTING
    if (_sortType == "low_high") {
      temp.sort((a, b) =>
          (double.tryParse(a.price) ?? 0)
              .compareTo(double.tryParse(b.price) ?? 0));
    }

    if (_sortType == "high_low") {
      temp.sort((a, b) =>
          (double.tryParse(b.price) ?? 0)
              .compareTo(double.tryParse(a.price) ?? 0));
    }

    if (_sortType == "latest") {
      temp = temp.reversed.toList();
    }

    products = temp;
  }

  /// 🔥 RESET FILTERS
  void resetFilters() {
    _sortType = "latest";
    _onSaleOnly = false;
    _currentRange = RangeValues(_minPrice, _maxPrice);
    _applyFilters();
    notifyListeners();
  }

  /// 🔥 CLEAR ALL
  void clearProducts() {
    products = [];
    _allProducts = [];
    selectedCategoryId = null;
    notifyListeners();
  }
}