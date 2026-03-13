import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order_model.dart';

class OrderRepository {

  final String baseUrl = "https://woo.techrlp.co.in/api";

  /// ================= GET TOKEN =================
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  /// ================= FETCH ORDERS =================
  Future<List<OrderModel>> fetchOrders() async {

    final token = await _getToken();

    if (token == null) {
      throw Exception("Session expired. Please login again.");
    }

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/orders"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final data = jsonDecode(response.body);

      /// TOKEN EXPIRED
      if (response.statusCode == 401) {
        throw Exception("Session expired. Please login again.");
      }

      /// SUCCESS
      if (response.statusCode == 200) {

        final List orders = data["data"] ?? [];

        return orders
            .map((e) => OrderModel.fromJson(e))
            .toList();
      }

      /// OTHER ERROR
      throw Exception(data["message"] ?? "Failed to load orders");

    } catch (e) {

      throw Exception("Network error. Please try again.");

    }
  }

  /// ================= CANCEL ORDER =================
  Future<void> cancelOrder(int orderId) async {

    final token = await _getToken();

    if (token == null) {
      throw Exception("Session expired. Please login again.");
    }

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/orders/$orderId/cancel"),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 401) {
        throw Exception("Session expired. Please login again.");
      }

      if (response.statusCode == 200) {
        return;
      }

      throw Exception(data["message"] ?? "Failed to cancel order");

    } catch (e) {

      throw Exception("Network error. Please try again.");

    }
  }

}