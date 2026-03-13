import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woo/models/user_model.dart';

class AuthRepository {
  final String baseUrl = "https://woo.techrlp.co.in/api";

  /// ================= COMMON HEADERS =================
  Future<Map<String, String>> _headers({bool auth = false}) async {
    final Map<String, String> headerMap = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    if (auth) {
      final token = await getToken();
      if (token != null) {
        headerMap["Authorization"] = "Bearer $token";
      }
    }
    return headerMap;
  }

  /// ================= LOGIN =================
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: await _headers(),
        body: jsonEncode({
          "email": email,
          "password": password
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return UserModel.fromJson(data);
      } else {
        throw Exception(data["message"] ?? "Login failed. Please check your credentials.");
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Network error. Please check your internet connection.");
    }
  }

  /// ================= REGISTER =================
  Future<UserModel> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: await _headers(),
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(data);
      } else {
        // Backend validation errors (e.g., Email already taken) yahan se pass honge
        throw Exception(data["message"] ?? "Registration failed. Please try again.");
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Network error. Registration could not be completed.");
    }
  }

  /// ================= GET TOKEN =================
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  /// ================= LOGOUT =================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // 🔥 Sabhi user-specific local data ko clear karna zaroori hai
    await prefs.clear(); 
  }

  /// ================= UPDATE PROFILE =================
  Future<UserModel> updateProfile({
    required String name,
    required String email,
  }) async {
    final token = await getToken();

    if (token == null) {
      throw Exception("Session expired. Please login again.");
    }

    try {
      final response = await http.put(
        Uri.parse("$baseUrl/update-profile"),
        headers: await _headers(auth: true),
        body: jsonEncode({
          "name": name,
          "email": email,
        }),
      );

      final data = jsonDecode(response.body);

      // Token invalid hone par session clear karna
      if (response.statusCode == 401) {
        await logout();
        throw Exception("Session expired. Please login again.");
      }

      if (response.statusCode == 200) {
        // API response structure ke mutabiq map karna
        return UserModel.fromJson({
          "token": token,
          "user": data["user"] ?? data["data"], 
        });
      }

      throw Exception(data["message"] ?? "Profile update failed.");
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Network error during profile update.");
    }
  }
}