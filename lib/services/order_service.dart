import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OrderService {

  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> lineItems,
    required Map<String, dynamic> billing,
  }) async {

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.post(
      Uri.parse("https://woo.techrlp.co.in/api/create-order"),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "payment_method": "cod",
        "billing": billing,
        "line_items": lineItems,
      }),
    );

    return jsonDecode(response.body);
  }
}