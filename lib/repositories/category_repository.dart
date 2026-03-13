import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';

class CategoryRepository {

  Future<List<CategoryModel>> fetchCategories() async {

    final response = await http.get(
      Uri.parse("https://woo.techrlp.co.in/api/categories"),
    );

    if (response.statusCode == 200) {

      final jsonData = jsonDecode(response.body);

      List data = jsonData['data'];

      return data
          .map((item) => CategoryModel.fromJson(item))
          .toList();

    } else {
      throw Exception("Failed to load categories");
    }
  }
}