import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:woo/viewmodels/cart_viewmodel.dart';
import 'package:woo/viewmodels/address_viewmodel.dart';
import 'package:woo/views/address/address_list_page.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int selectedPaymentIndex = 0;
  bool isLoading = false;
  bool isInitializing = true; 

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final addressVM = context.read<AddressViewModel>();
    if (addressVM.selectedAddress == null) {
      await addressVM.loadAddresses();
    }
    if (mounted) {
      setState(() {
        isInitializing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final addressVM = context.watch<AddressViewModel>();
    final address = addressVM.selectedAddress;

    const double deliveryFee = 40;
    const double discount = 10;
    final double total = cartVM.totalAmount + deliveryFee - discount;
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // Uses AppTheme background
      appBar: AppBar(
        elevation: 0,
        // AppBar color is handled by AppTheme, no need to hardcode
        title: const Text(
          "Checkout",
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        centerTitle: true,
      ),
      body: isInitializing 
        ? Center(child: CircularProgressIndicator(color: color.primary))
        : Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 📍 ADDRESS SECTION
                _sectionTitle("Delivery Details", color.onSurface),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: color.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.outline.withOpacity(0.08)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.primary.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.location_on_rounded, color: color.primary, size: 26),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: address == null
                            ? const Text(
                                "No address found. Tap to add.",
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w500, color: Colors.redAccent),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${address.name} • ${address.label.toUpperCase()}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: color.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "${address.address}, ${address.city}",
                                    style: TextStyle(
                                      color: color.onSurface.withOpacity(0.55),
                                      fontSize: 13.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit_note_rounded, color: color.primary, size: 28),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddressListPage(),
                            ),
                          );
                          setState(() {}); 
                        },
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                /// 💳 PAYMENT SECTION
                _sectionTitle("Payment Method", color.onSurface),
                const SizedBox(height: 12),
                _paymentTile(0, "Cash on Delivery", Icons.money_rounded, color),
                const SizedBox(height: 12),
                _paymentTile(1, "Razorpay Online", Icons.bolt_rounded, color),

                const SizedBox(height: 32),

                /// 🧾 SUMMARY SECTION
                _sectionTitle("Order Summary", color.onSurface),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  decoration: BoxDecoration(
                    color: color.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.outline.withOpacity(0.08)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      _summaryRow("Items Total", "₹${cartVM.totalAmount.toStringAsFixed(0)}", theme),
                      _summaryRow("Delivery Fee", "₹40", theme),
                      _summaryRow("Discount", "-₹10", theme, isDiscount: true),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Divider(height: 1, thickness: 1, color: color.outline.withOpacity(0.1)),
                      ),
                      _summaryRow(
                        "Total Amount",
                        "₹${total.toStringAsFixed(0)}",
                        theme,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 140), // Extra padding to avoid button overlap
              ],
            ),
          ),

          /// 🔥 PLACE ORDER BUTTON (Fixed Gradient Bottom)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 20),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor, // Blends with background
                boxShadow: [
                  BoxShadow(
                    color: theme.scaffoldBackgroundColor.withOpacity(0.9),
                    blurRadius: 20,
                    spreadRadius: 10,
                    offset: const Offset(0, -10), // creates a fade effect
                  )
                ],
              ),
              child: SafeArea(
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        color.primary,
                        color.secondary, // Theme's deep to light orange
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.primary.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: isLoading || isInitializing ? null : () => _placeOrder(context),
                      child: Center(
                        child: isLoading
                            ? const SizedBox(
                                height: 26,
                                width: 26,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                "PLACE ORDER • ₹${total.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: textColor.withOpacity(0.9),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _paymentTile(int index, String title, IconData icon, ColorScheme color) {
    bool selected = selectedPaymentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => selectedPaymentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: selected ? color.primary.withOpacity(0.06) : color.surface,
          border: Border.all(
            color: selected ? color.primary : color.outline.withOpacity(0.15),
            width: selected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? color.primary : Colors.grey.shade400, size: 26),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? color.primary : color.onSurface.withOpacity(0.8),
              ),
            ),
            const Spacer(),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: selected ? [
                  BoxShadow(color: color.primary.withOpacity(0.2), blurRadius: 8, spreadRadius: 2)
                ] : null,
              ),
              child: Icon(
                selected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
                color: selected ? color.primary : Colors.grey.shade300,
                size: 24,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String title, String value, ThemeData theme,
      {bool isTotal = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTotal ? 16.5 : 14.5,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
              color: isTotal
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18.5 : 15,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
              color: isDiscount
                  ? const Color(0xFF388E3C) // A nice, deep material green
                  : isTotal ? theme.colorScheme.primary : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _placeOrder(BuildContext context) async {
    final cartVM = context.read<CartViewModel>();
    final addressVM = context.read<AddressViewModel>();
    final address = addressVM.selectedAddress;

    if (address == null) {
      _showError("Please select a delivery address");
      return;
    }

    if (cartVM.cartItems.isEmpty) {
      _showError("Your cart is empty");
      return;
    }

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;

      final token = prefs.getString('token');
      
      String userEmail = prefs.getString('email') ?? "";
      if (userEmail.trim().isEmpty) {
        userEmail = "customer@wooapp.com"; 
      }

      if (token == null) {
        _showError("Login expired. Please login again.");
        return;
      }

      List<String> nameParts = address.name.trim().split(" ");
      String firstName = nameParts.isNotEmpty ? nameParts.first : "Customer";
      String lastName = nameParts.length > 1 ? nameParts.sublist(1).join(" ") : ".";

      final billing = {
        "first_name": firstName,
        "last_name": lastName, 
        "email": userEmail,    
        "address_1": address.address,
        "city": address.city,
        "state": address.state,
        "postcode": address.pincode,
        "country": "IN",
        "phone": address.phone
      };

      final lineItems = cartVM.cartItems.map((item) {
        return {
          "product_id": int.tryParse(item.product.id.toString()) ?? 0,
          "quantity": item.quantity
        };
      }).toList();

      final response = await http.post(
        Uri.parse("https://woo.techrlp.co.in/api/create-order"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "payment_method": selectedPaymentIndex == 0 ? "cod" : "razorpay",
          "billing": billing,
          "line_items": lineItems,
        }),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data["success"] == true) {
        cartVM.clearCart();
        _showSuccess(data["data"]["id"]);
      } else {
        debugPrint("API Error Response: ${response.body}");
        _showError(data["message"] ?? "Failed to place order. Server rejected.");
      }
    } catch (e) {
      debugPrint("Checkout Catch Error: $e");
      _showError("Network error. Please check your connection.");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showSuccess(dynamic id) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Column(
          children: [
            Icon(Icons.check_circle_rounded, color: Color(0xFF388E3C), size: 70),
            SizedBox(height: 16),
            Text("Order Placed!", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
          ],
        ),
        content: Text(
          "Your order #$id has been successfully created. Thank you for shopping with us!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.only(bottom: 24),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text("Continue Shopping", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent.shade700,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        elevation: 6,
      ),
    );
  }
}