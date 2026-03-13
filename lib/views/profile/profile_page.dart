import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:woo/views/orders/order_history_page.dart';
import 'package:woo/views/profile/edit_profile_sheet.dart';
import 'package:woo/views/address/address_list_page.dart'; // Added Address List Import
// TODO: Uncomment these when the pages are created
// import 'package:woo/views/wishlist/wishlist_page.dart';
// import 'package:woo/views/payment/payment_methods_page.dart';
// import 'package:woo/views/support/help_support_page.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../auth/login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final authVM = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "My Profile",
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: color.primary, // Matches the new header
        foregroundColor: Colors.white,
      ),
      body: !authVM.isLoggedIn
          ? _buildLoginRequired(context, color)
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  /// ================= 🌟 PROFILE HEADER (GRADIENT) =================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 10, bottom: 40),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color.primary, color.secondary],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.primary.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        /// Avatar with Border
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            backgroundImage: authVM.user?.image != null
                                ? NetworkImage(authVM.user!.image!)
                                : null,
                            child: authVM.user?.image == null
                                ? Icon(Icons.person_rounded,
                                    size: 55, color: color.primary.withOpacity(0.5))
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),

                        /// Name
                        Text(
                          authVM.user?.name ?? "Guest User",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),

                        /// Email
                        Text(
                          authVM.user?.email ?? "",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),

                        /// Edit Button (Glassmorphism effect)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.2),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(color: Colors.white70, width: 1),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          ),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent, // For smooth rounded corners
                              builder: (_) => Container(
                                decoration: BoxDecoration(
                                  color: theme.scaffoldBackgroundColor,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(30),
                                  ),
                                ),
                                child: const EditProfileSheet(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// ================= 📋 MENU OPTIONS =================
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Dashboard",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: color.onSurface.withOpacity(0.5),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        _profileTile(
                          context,
                          icon: Icons.shopping_bag_rounded,
                          title: "My Orders",
                          subtitle: "Check your order status",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const OrderHistoryPage()),
                          ),
                        ),
                        _profileTile(
                          context,
                          icon: Icons.favorite_rounded,
                          title: "Wishlist",
                          subtitle: "Your saved items",
                          onTap: () {
                            // TODO: Replace with actual routing when WishlistPage is ready
                            // Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistPage()));
                            _showComingSoonMsg(context, "Wishlist Page");
                          },
                        ),
                        _profileTile(
                          context,
                          icon: Icons.location_on_rounded,
                          title: "My Addresses",
                          subtitle: "Manage delivery addresses",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AddressListPage()),
                          ),
                        ),
                        _profileTile(
                          context,
                          icon: Icons.credit_card_rounded,
                          title: "Payment Methods",
                          subtitle: "Manage your cards",
                          onTap: () {
                            // TODO: Replace with actual routing when PaymentMethodsPage is ready
                            // Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsPage()));
                            _showComingSoonMsg(context, "Payment Methods");
                          },
                        ),
                        _profileTile(
                          context,
                          icon: Icons.help_rounded,
                          title: "Help & Support",
                          subtitle: "Reach out to us",
                          onTap: () {
                            // TODO: Replace with actual routing when HelpSupportPage is ready
                            // Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportPage()));
                            _showComingSoonMsg(context, "Help & Support");
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// ================= 🚪 LOGOUT BUTTON =================
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.shade100.withOpacity(0.2),
                        foregroundColor: Colors.redAccent.shade700,
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.redAccent.shade200, width: 1.5),
                        ),
                      ),
                      onPressed: () => _showLogoutDialog(context, authVM),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text(
                        "Logout",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  /// ================= 🔔 HELPER: COMING SOON SNACKBAR =================
  void _showComingSoonMsg(BuildContext context, String featureName) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$featureName is coming soon!"),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// ================= 🔒 LOGIN REQUIRED STATE =================
  Widget _buildLoginRequired(BuildContext context, ColorScheme color) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: color.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: color.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock_person_rounded, size: 70, color: color.primary),
              ),
              const SizedBox(height: 24),
              const Text(
                "Login Required",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                "Please login or create an account to view your profile and manage orders.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: color.onSurface.withOpacity(0.6), height: 1.4),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 55),
                  elevation: 5,
                  shadowColor: color.primary.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: const Text("Login Now", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= 📋 PROFILE TILE WIDGET =================
  Widget _profileTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final color = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.outline.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color.primary, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: color.onSurface.withOpacity(0.5)),
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color.onSurface.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
      ),
    );
  }

  /// ================= 🚪 LOGOUT DIALOG =================
  void _showLogoutDialog(BuildContext context, AuthViewModel authVM) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Column(
            children: [
              Icon(Icons.logout_rounded, color: Colors.redAccent, size: 50),
              SizedBox(height: 16),
              Text("Logout", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
            ],
          ),
          content: const Text(
            "Are you sure you want to log out of your account?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.only(bottom: 20),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                Navigator.pop(context);
                await authVM.logout(context);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              child: const Text("Yes, Logout", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}