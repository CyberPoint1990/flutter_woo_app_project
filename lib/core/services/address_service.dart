import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AddressService {

  final String baseUrl = "https://woo.techrlp.co.in/api";

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  Future getAddresses() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse("$baseUrl/addresses"),
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json"
      },
    );

    return jsonDecode(response.body);
  }

  Future addAddress(Map body) async {
    final token = await _getToken();

    return await http.post(
      Uri.parse("$baseUrl/addresses"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(body),
    );
  }

  Future updateAddress(int id, Map body) async {
    final token = await _getToken();

    return await http.put(
      Uri.parse("$baseUrl/addresses/$id"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(body),
    );
  }

  Future deleteAddress(int id) async {
    final token = await _getToken();

    return await http.delete(
      Uri.parse("$baseUrl/addresses/$id"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );
  }

  Future setDefault(int id) async {
    final token = await _getToken();

    return await http.post(
      Uri.parse("$baseUrl/addresses/$id/default"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );
  }
}  