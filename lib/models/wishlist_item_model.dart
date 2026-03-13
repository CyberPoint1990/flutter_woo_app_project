import 'product_model.dart';

class WishlistItemModel {
  final ProductModel product;

  WishlistItemModel({
    required this.product,
  });

  /// 📦 Convert WishlistItemModel to Map (To save in Hive/Json)
  Map<String, dynamic> toJson() {
    return {
      "product": product.toJson(), // 🔥 Ensure ProductModel has image in its toJson
    };
  }

  /// 🔄 Convert Map (From Hive/Json) to WishlistItemModel
  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      product: ProductModel.fromJson(
        Map<String, dynamic>.from(json["product"]), // 🔥 Safe casting for image & data
      ),
    );
  }

  /// 🖇 Helper to copy object
  WishlistItemModel copyWith({
    ProductModel? product,
  }) {
    return WishlistItemModel(
      product: product ?? this.product,
    );
  }
}