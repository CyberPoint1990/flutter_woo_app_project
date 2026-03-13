import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  int quantity;

  CartItemModel({
    required this.product,
    this.quantity = 1,
  });

  /// 💰 Total price calculation for this item
  /// Isko double ke bajaye num use karna behtar hai calculation error se bachne ke liye
  double get totalPrice {
    final price = double.tryParse(product.price.toString()) ?? 0;
    return price * quantity;
  }

  /// 🔄 Convert Map (from Hive/Json) to CartItemModel
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      // 🔥 Map<String, dynamic>.from use karna zaroori hai Hive mapping errors se bachne ke liye
      product: ProductModel.fromJson(
        Map<String, dynamic>.from(json['product'] ?? {}),
      ),
      quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity'].toString()) ?? 1,
    );
  }

  /// 📦 Convert CartItemModel to Map (to save in Hive/Json)
  Map<String, dynamic> toJson() {
    return {
      // 🔥 Ensure product.toJson() contains the image field
      "product": product.toJson(), 
      "quantity": quantity,
      "total_item_price": totalPrice, // Debugging ya analytics ke liye useful hai
    };
  }

  /// 🖇 Helper to copy object with new values (Immutable state updates ke liye)
  CartItemModel copyWith({
    ProductModel? product,
    int? quantity,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}