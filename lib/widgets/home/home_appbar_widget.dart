import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:woo/views/address/location_picker_sheet.dart';
import 'package:woo/views/cart/cart_page.dart';
import 'package:woo/views/profile/profile_page.dart';
import 'package:woo/views/wishlist/wishlist_page.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../../core/services/location_service.dart';
import 'package:geocoding/geocoding.dart';

class HomeAppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final bool isOnline;
  final VoidCallback onLogout;

  const HomeAppBarWidget({
    super.key,
    required this.onLogout,
    this.isOnline = true,
  });

  @override
  State<HomeAppBarWidget> createState() => _HomeAppBarWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(85); // Height slightly increased for better breathing space
}

class _HomeAppBarWidgetState extends State<HomeAppBarWidget> with SingleTickerProviderStateMixin {
  String location = "Detecting...";
  bool isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      setState(() => isLoadingLocation = true);
      final position = await LocationService.getCurrentLocation();
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks.first;
      setState(() {
        location = "${place.locality ?? ""}, ${place.administrativeArea ?? ""}";
        isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        location = "Select Location";
        isLoadingLocation = false;
      });
    }
  }

  Future<void> _openLocationPicker() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LocationPickerSheet(),
    );
    if (result != null && result is Map) {
      setState(() {
        location = result["address"] ?? "Select Location";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authVM = context.watch<AuthViewModel>();
    final cartVM = context.watch<CartViewModel>();
    final wishlistVM = context.watch<WishlistViewModel>();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              // 👤 PREMIUM PROFILE AVATAR
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 2),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    backgroundImage: (authVM.user?.image != null && authVM.user!.image!.isNotEmpty)
                        ? NetworkImage(authVM.user!.image!)
                        : null,
                    child: (authVM.user?.image == null)
                        ? Text(
                            authVM.userName.isNotEmpty ? authVM.userName[0].toUpperCase() : "U",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // 📍 DYNAMIC LOCATION SECTION
              Expanded(
                child: InkWell(
                  onTap: _openLocationPicker,
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded, size: 14, color: Colors.white.withOpacity(0.8)),
                          const SizedBox(width: 4),
                          Text(
                            "DELIVER TO",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Colors.white70),
                        ],
                      ),
                      const SizedBox(height: 2),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          isLoadingLocation ? "Detecting..." : location,
                          key: ValueKey(location),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ❤️ ACTIONS (WISHLIST & CART)
              _buildModernActionIcon(
                context,
                icon: Icons.favorite_rounded,
                badge: wishlistVM.items.length,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistPage())),
              ),
              const SizedBox(width: 10),
              _buildModernActionIcon(
                context,
                icon: Icons.shopping_cart_rounded,
                badge: cartVM.totalQuantity,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernActionIcon(
    BuildContext context, {
    required IconData icon,
    int badge = 0,
    required VoidCallback onTap,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
        if (badge > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white, // White badge with black text looks very premium on orange
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2)),
                ],
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Center(
                child: Text(
                  badge > 9 ? "9+" : badge.toString(),
                  style: const TextStyle(
                    color: Colors.black, // High contrast
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}