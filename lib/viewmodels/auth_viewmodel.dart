import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Add this for Provider.of
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woo/models/user_model.dart';
import 'package:woo/repositories/auth_repository.dart';
import 'package:woo/viewmodels/cart_viewmodel.dart'; // Import CartViewModel
import 'package:woo/viewmodels/wishlist_viewmodel.dart'; // Import WishlistViewModel

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  bool isLoading = false;
  UserModel? user;
  String? errorMessage;

  /// ================= LOGIN =================
  Future<void> login(String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loggedInUser = await _repository.login(email, password);
      user = loggedInUser;

      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString("token", loggedInUser.token);
      await prefs.setString("name", loggedInUser.name);
      await prefs.setString("email", loggedInUser.email);
      await prefs.setInt("id", loggedInUser.id);

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// ================= REGISTER =================
  Future<void> register(String name, String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final registeredUser = await _repository.register(name, email, password);
      user = registeredUser;

      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString("token", registeredUser.token);
      await prefs.setString("name", registeredUser.name);
      await prefs.setString("email", registeredUser.email);
      await prefs.setInt("id", registeredUser.id);

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// ================= AUTO LOGIN =================
  Future<void> loadUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token != null) {
      user = UserModel(
        token: token,
        id: prefs.getInt("id") ?? 0,
        name: prefs.getString("name") ?? "",
        email: prefs.getString("email") ?? "",
      );
      notifyListeners();
    }
  }

  /// ================= UPDATE PROFILE =================
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      final updatedUser = await _repository.updateProfile(
        name: name,
        email: email,
      );

      user = user?.copyWith(
        name: updatedUser.name,
        email: updatedUser.email,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("name", user!.name);
      await prefs.setString("email", user!.email);

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// ================= LOGOUT & CLEANUP =================
  /// 🔥 Context is now required to trigger other ViewModel resets
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Local storage clear karein
    await prefs.clear(); 
    
    // 2. 🔥 Cart aur Wishlist memory reset karein
    // ensure 'clearCartLocally' and 'clearWishlistLocally' exist in those VMs
    Provider.of<CartViewModel>(context, listen: false).clearCartLocally();
    Provider.of<WishlistViewModel>(context, listen: false).clearWishlistLocally();
    
    user = null;
    notifyListeners();
  }

  /// ================= TOKEN EXPIRED HANDLER =================
  Future<void> handleTokenExpired(BuildContext context) async {
    await logout(context);
  }

  /// ================= GETTERS =================
  bool get isLoggedIn => user != null;
  int get userId => user?.id ?? 0;
  String get userName => user?.name ?? "Guest User";
  String get userEmail => user?.email ?? "guest@email.com";
}