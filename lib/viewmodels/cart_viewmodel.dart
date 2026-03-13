import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';

class CartViewModel extends ChangeNotifier {
  // Box name constant for consistency
  static const String boxName = 'cartBox';
  final List<CartItemModel> _cartItems = [];

  List<CartItemModel> get cartItems => _cartItems;

  CartViewModel() {
    loadCart(); // App start hote hi cart load karega
  }

  // 🔥 Unique key based on User ID (Multi-user support)
  Future<String?> _getCartKey() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("id");
    return userId != null ? "cart_$userId" : null;
  }

  /// ================= LOAD CART (With Image Persistence) =================
  Future<void> loadCart() async {
    final cartKey = await _getCartKey();
    
    if (cartKey == null) {
      _cartItems.clear();
      notifyListeners();
      return;
    }

    try {
      // Ensure box is open
      if (!Hive.isBoxOpen(boxName)) {
        await Hive.openBox(boxName);
      }

      final box = Hive.box(boxName);
      final dynamic data = box.get(cartKey);

      if (data != null && data is List) {
        _cartItems.clear();
        for (var item in data) {
          // 🔥 Explicitly casting to Map to ensure 'image' key is read correctly
          final Map<String, dynamic> itemMap = Map<String, dynamic>.from(item);
          _cartItems.add(CartItemModel.fromJson(itemMap));
        }
      }
    } catch (e) {
      debugPrint("Cart Load Error: $e");
    }
    
    notifyListeners();
  }

  /// ================= SAVE CART (Permanent Storage) =================
  Future<void> _saveCart() async {
    final cartKey = await _getCartKey();
    if (cartKey == null) return;

    try {
      final box = Hive.box(boxName);
      // 🔥 Convert each item (Product + Image + Qty) to JSON
      final List<Map<String, dynamic>> data = _cartItems.map((item) => item.toJson()).toList();
      await box.put(cartKey, data);
    } catch (e) {
      debugPrint("Cart Save Error: $e");
    }
  }

  // --- Utility Methods ---
  
  void addToCart(ProductModel product) {
    final index = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      _cartItems[index].quantity++;
    } else {
      _cartItems.add(CartItemModel(product: product));
    }
    _saveCart(); // Save immediately to Hive
    notifyListeners();
  }

  void increaseQuantity(ProductModel product) {
    final index = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      _cartItems[index].quantity++;
      _saveCart();
      notifyListeners();
    }
  }

  void decreaseQuantity(ProductModel product) {
    final index = _cartItems.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].quantity--;
      } else {
        _cartItems.removeAt(index);
      }
      _saveCart();
      notifyListeners();
    }
  }

  void removeFromCart(ProductModel product) {
    _cartItems.removeWhere((item) => item.product.id == product.id);
    _saveCart();
    notifyListeners();
  }

  void clearCart() async {
    final cartKey = await _getCartKey();
    _cartItems.clear();
    if (cartKey != null) {
      final box = Hive.box(boxName);
      await box.delete(cartKey);
    }
    notifyListeners();
  }

  void clearCartLocally() {
    _cartItems.clear();
    notifyListeners();
  }

  // --- Getters for UI ---
  double get totalAmount {
    double total = 0;
    for (var item in _cartItems) {
      final price = double.tryParse(item.product.price) ?? 0;
      total += price * item.quantity;
    }
    return total;
  }

  int get totalQuantity {
    int total = 0;
    for (var item in _cartItems) {
      total += item.quantity;
    }
    return total;
  }
}