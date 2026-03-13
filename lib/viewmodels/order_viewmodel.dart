import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class OrderViewModel extends ChangeNotifier {

  final OrderRepository _repository = OrderRepository();

  List<OrderModel> orders = [];

  bool isLoading = false;
  bool isCancelling = false;

  String? errorMessage;

  /// ================= LOAD ORDERS =================
  Future<void> loadOrders() async {

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {

      orders = await _repository.fetchOrders();

    } catch (e) {

      errorMessage = e.toString();

      debugPrint("Order Load Error: $e");

    }

    isLoading = false;
    notifyListeners();
  }

  /// ================= REFRESH ORDERS =================
  Future<void> refreshOrders() async {

    try {

      orders = await _repository.fetchOrders();
      notifyListeners();

    } catch (e) {

      errorMessage = e.toString();
      notifyListeners();

    }

  }

  /// ================= CANCEL ORDER =================
  Future<void> cancelOrder(int id) async {

    isCancelling = true;
    notifyListeners();

    try {

      await _repository.cancelOrder(id);

      /// remove cancelled order locally
      orders.removeWhere((order) => order.id == id);

    } catch (e) {

      errorMessage = e.toString();

    }

    isCancelling = false;
    notifyListeners();
  }

}