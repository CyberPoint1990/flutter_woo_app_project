import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/address_viewmodel.dart';
import 'add_address_page.dart'; // Ensure this import matches your file structure

class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  @override
  void initState() {
    super.initState();
    // Fetch addresses when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddressViewModel>().loadAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddressViewModel>();
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "My Addresses",
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: vm.loading
          ? Center(
              child: CircularProgressIndicator(color: color.primary),
            )
          : vm.addresses.isEmpty
              ? _buildEmptyState(color)
              : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 100), // Bottom padding for FAB
                  itemCount: vm.addresses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, i) {
                    final a = vm.addresses[i];
                    final isSelected = vm.selectedAddress?.id == a.id;

                    return GestureDetector(
                      onTap: () {
                        // Select address and return to previous screen (Checkout)
                        vm.selectAddress(a);
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? color.primary.withOpacity(0.05) : color.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? color.primary : color.outline.withOpacity(0.1),
                            width: isSelected ? 1.5 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Icon based on label
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: color.primary.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _getIconForLabel(a.label),
                                    color: color.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            a.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          _buildLabelChip(a.label, color),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "${a.address}, ${a.city}\n${a.state} - ${a.pincode}",
                                        style: TextStyle(
                                          color: color.onSurface.withOpacity(0.6),
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Phone: ${a.phone}",
                                        style: TextStyle(
                                          color: color.onSurface.withOpacity(0.8),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Divider(color: color.outline.withOpacity(0.1)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Default Address Indicator / Button
                                a.isDefault
                                    ? Row(
                                        children: [
                                          Icon(Icons.check_circle_rounded, color: color.primary, size: 18),
                                          const SizedBox(width: 6),
                                          Text(
                                            "Default Address",
                                            style: TextStyle(
                                                color: color.primary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13),
                                          )
                                        ],
                                      )
                                    : TextButton.icon(
                                        onPressed: () => vm.setDefault(a.id),
                                        icon: Icon(Icons.star_border_rounded, color: color.onSurface.withOpacity(0.5), size: 18),
                                        label: Text(
                                          "Set as Default",
                                          style: TextStyle(color: color.onSurface.withOpacity(0.6)),
                                        ),
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          alignment: Alignment.centerLeft,
                                        ),
                                      ),

                                // Delete Button
                                IconButton(
                                  icon: Icon(Icons.delete_outline_rounded, color: Colors.redAccent.shade400),
                                  onPressed: () => _confirmDelete(context, vm, a.id),
                                  tooltip: "Delete Address",
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.all(8),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),

      // Premium Extended FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddAddressPage()),
          );
        },
        backgroundColor: color.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text(
          "Add New Address",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
      ),
    );
  }

  // Helper to show dynamic icons
  IconData _getIconForLabel(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'office':
        return Icons.work_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  // Label Chip (Home, Office, etc)
  Widget _buildLabelChip(String label, ColorScheme color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color.primary,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Empty State UI
  Widget _buildEmptyState(ColorScheme color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off_rounded, size: 80, color: color.outline.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            "No Addresses Found",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color.onSurface.withOpacity(0.7)),
          ),
          const SizedBox(height: 8),
          Text(
            "Add a delivery address to proceed.",
            style: TextStyle(color: color.onSurface.withOpacity(0.5)),
          )
        ],
      ),
    );
  }

  // Delete Confirmation Dialog
  void _confirmDelete(BuildContext context, AddressViewModel vm, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Address?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to delete this address? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () {
              vm.deleteAddress(id);
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          )
        ],
      ),
    );
  }
}