import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductRepository {

  Future<List<ProductModel>> fetchProductsByCategory(int categoryId) async {

    final response = await http.get(
      Uri.parse(
        "https://woo.techrlp.co.in/api/products?category=$categoryId",
      ),
    );

    if (response.statusCode == 200) {

      final jsonData = jsonDecode(response.body);

      List data = jsonData['data'];

      return data
          .map((item) => ProductModel.fromJson(item))
          .toList();

    } else {
      throw Exception("Failed to load products");
    }
  }
}