class OrderModel {
  final int id;
  final String status;
  final double total;
  final DateTime createdAt;
  final List<OrderItem> items;

  OrderModel({
    required this.id,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      status: json['status'] ?? "pending",
      total: double.tryParse(json['total'].toString()) ?? 0,

      // API field
      createdAt: DateTime.parse(json['date_created']),

      // WooCommerce line items
      items: json['line_items'] != null
          ? List<OrderItem>.from(
              json['line_items'].map((e) => OrderItem.fromJson(e)),
            )
          : [],
    );
  }
}

class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final String? image;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.image,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'],
      productName: json['name'] ?? "",
      quantity: json['quantity'],
      price: double.tryParse(json['price'].toString()) ?? 0,

      // product image
      image: json['image'] != null ? json['image']['src'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "product_id": productId,
      "quantity": quantity,
    };
  }
}