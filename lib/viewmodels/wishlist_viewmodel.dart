import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class WishlistViewModel extends ChangeNotifier {
  static const String boxName = "wishlistBox";
  
  final List<ProductModel> _items = [];

  List<ProductModel> get items => List.unmodifiable(_items);
  int get count => _items.length;

  WishlistViewModel() {
    initWishlist(); // Initial load call
  }

  /// 🔥 Ensure Box is open before anything else
  Future<void> initWishlist() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
    await loadWishlist();
  }

  /// 🔑 UNIQUE USER KEY
  Future<String?> _getWishlistKey() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("id");
    return userId != null ? "wishlist_$userId" : null;
  }

  /// ================= LOAD WISHLIST (Fixed Mapping) =================
  Future<void> loadWishlist() async {
    final String? userKey = await _getWishlistKey();
    
    if (userKey == null) {
      _items.clear();
      notifyListeners();
      return;
    }

    try {
      final box = Hive.box(boxName);
      final stored = box.get(userKey);

      if (stored != null && stored is List) {
        _items.clear();
        for (var e in stored) {
          // 🔥 Explicitly casting to ensure 'image' and other fields are preserved
          final Map<String, dynamic> productMap = Map<String, dynamic>.from(e);
          _items.add(ProductModel.fromJson(productMap));
        }
      }
    } catch (e) {
      debugPrint("Wishlist Load Error: $e");
    }

    notifyListeners();
  }

  /// ================= SAVE WISHLIST =================
  Future<void> _saveToHive() async {
    final String? userKey = await _getWishlistKey();
    if (userKey == null) return;

    try {
      final box = Hive.box(boxName);
      // 🔥 Saving full JSON (including image URL)
      final jsonList = _items.map((e) => e.toJson()).toList();
      await box.put(userKey, jsonList);
    } catch (e) {
      debugPrint("Wishlist Save Error: $e");
    }
  }

  /// ✅ Logic to check existence
  bool isExist(ProductModel product) {
    return _items.any((p) => p.id == product.id);
  }

  /// 🔄 Toggle Wishlist (Add/Remove)
  void toggle(ProductModel product) {
    final index = _items.indexWhere((p) => p.id == product.id);

    if (index != -1) {
      _items.removeAt(index);
    } else {
      // Ensuring the product object being added has the image URL
      _items.add(product);
    }

    _saveToHive();
    notifyListeners();
  }

  void remove(ProductModel product) {
    _items.removeWhere((p) => p.id == product.id);
    _saveToHive();
    notifyListeners();
  }

  /// 🔥 Reset Locally (On Logout)
  void clearWishlistLocally() {
    _items.clear();
    notifyListeners();
  }

  /// 🗑 Permanent Clear
  void clear() async {
    final String? userKey = await _getWishlistKey();
    _items.clear();
    if (userKey != null) {
      final box = Hive.box(boxName);
      await box.delete(userKey);
    }
    notifyListeners();
  }
}