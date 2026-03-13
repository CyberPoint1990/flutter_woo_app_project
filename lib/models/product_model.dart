class ProductModel {
  final int id;
  final String name;
  final String price;
  final String regularPrice;
  final String description;
  final String shortDescription;
  final String image;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.regularPrice,
    required this.description,
    required this.shortDescription,
    required this.image,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String imageUrl = "";

    // 🔥 FIX 1: Check if data is coming from HIVE (Local Storage)
    if (json["image"] != null && json["image"] is String && json["image"].toString().isNotEmpty) {
      imageUrl = json["image"].toString();
    } 
    // 🔥 FIX 2: Check if data is coming from WooCommerce API
    else if (json["images"] != null && json["images"] is List && json["images"].isNotEmpty) {
      imageUrl = json["images"][0]["src"]?.toString() ?? "";
    }

    return ProductModel(
      id: json["id"] ?? 0,
      name: json["name"]?.toString() ?? "",
      price: (json["price"] ?? "0").toString(),
      regularPrice: (json["regular_price"] ?? "0").toString(),
      description: json["description"]?.toString() ?? "",
      shortDescription: json["short_description"]?.toString() ?? "",
      image: imageUrl.startsWith("http") ? imageUrl : "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "price": price,
      "regular_price": regularPrice,
      "description": description,
      "short_description": shortDescription,
      "image": image, // 🔥 Ab ye Hive mein save hoga aur upar se wapas bhi load hoga
    };
  }

  // 🔥 Helper: Sale Check
  bool get isOnSale {
    final r = double.tryParse(regularPrice) ?? 0;
    final p = double.tryParse(price) ?? 0;
    return r > p && r > 0;
  }

  // 🔥 Helper: Discount %
  int get discountPercent {
    final r = double.tryParse(regularPrice) ?? 0;
    final p = double.tryParse(price) ?? 0;
    if (r > 0 && r > p) {
      return (((r - p) / r) * 100).round();
    }
    return 0;
  }

  // 🔥 Helper: Clean Description (remove HTML)
  String get cleanDescription {
    return description.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  String get cleanShortDescription {
    return shortDescription.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}