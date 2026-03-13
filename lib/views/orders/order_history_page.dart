import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../../models/order_model.dart';
import 'order_timeline_page.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<OrderViewModel>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {

    final vm = context.watch<OrderViewModel>();
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Scaffold(

      backgroundColor: color.surface,

      appBar: AppBar(
        title: Text(
          "My Orders",
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),

        centerTitle: true,
        elevation: 0,
      ),

      body: vm.isLoading
          ? Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: color.primary,
              ),
            )

          : vm.orders.isEmpty
              ? _buildEmptyState(context)

              : RefreshIndicator(

                  color: color.primary,

                  onRefresh: () =>
                      context.read<OrderViewModel>().refreshOrders(),

                  child: ListView.separated(

                    padding: const EdgeInsets.all(16),

                    physics: const BouncingScrollPhysics(),

                    itemCount: vm.orders.length,

                    separatorBuilder: (_,__) =>
                        const SizedBox(height: 12),

                    itemBuilder: (context, index) {

                      final order = vm.orders[index];

                      if (order.items.isEmpty) {
                        return const SizedBox();
                      }

                      final item = order.items.first;

                      return _orderCard(context, order, item);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {

    final color = Theme.of(context).colorScheme;

    return Center(
      child: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: color.outline,
          ),

          const SizedBox(height: 16),

          Text(
            "No orders yet!",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color.outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(
      BuildContext context,
      OrderModel order,
      OrderItem item) {

    final color = Theme.of(context).colorScheme;

    return Container(

      decoration: BoxDecoration(

        color: color.surface,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: color.shadow.withOpacity(.05),
            blurRadius: 15,
            offset: const Offset(0,5),
          )
        ],
      ),

      child: Material(
        color: Colors.transparent,

        child: InkWell(

          borderRadius: BorderRadius.circular(20),

          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderTimelinePage(order: order),
            ),
          ),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    /// PRODUCT IMAGE
                    Container(

                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(15),

                        boxShadow: [
                          BoxShadow(
                            color: color.shadow.withOpacity(.1),
                            blurRadius: 5,
                          )
                        ],
                      ),

                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(15),

                        child: Image.network(
                          item.image ?? "",

                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,

                          errorBuilder: (_,__,___) =>
                              Container(
                            width: 80,
                            height: 80,
                            color: color.surfaceVariant,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: color.outline,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    /// ORDER DETAILS
                    Expanded(
                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Text(
                            item.productName,

                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: color.onSurface,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            "Order ID: #${order.id}",

                            style: TextStyle(
                              color: color.outline,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 8),

                          _statusBadge(context, order.status),
                        ],
                      ),
                    ),

                    /// CANCEL BUTTON
                    if (order.status == "pending" ||
                        order.status == "processing")

                      IconButton(

                        icon: Icon(
                          Icons.cancel_outlined,
                          color: color.error,
                          size: 22,
                        ),

                        onPressed: () =>
                            _showCancelDialog(context, order.id),
                      ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),

                /// BOTTOM INFO
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,

                  children: [

                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Text(
                          "Total Amount",

                          style: TextStyle(
                            color: color.outline,
                            fontSize: 11,
                          ),
                        ),

                        Text(
                          "₹${order.total.toStringAsFixed(2)}",

                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: color.primary,
                          ),
                        ),
                      ],
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),

                      decoration: BoxDecoration(
                        color: color.surfaceVariant,
                        borderRadius:
                            BorderRadius.circular(10),
                      ),

                      child: Text(
                        _formatDate(order.createdAt),

                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(BuildContext context, String status) {

    final color = Theme.of(context).colorScheme;

    Color badgeColor;
    IconData icon;

    switch (status.toLowerCase()) {

      case "processing":
        badgeColor = Colors.orange;
        icon = Icons.autorenew_rounded;
        break;

      case "completed":
        badgeColor = Colors.green;
        icon = Icons.verified_rounded;
        break;

      case "cancelled":
        badgeColor = color.error;
        icon = Icons.error_outline_rounded;
        break;

      default:
        badgeColor = color.primary;
        icon = Icons.local_shipping_rounded;
    }

    return Container(

      padding: const EdgeInsets.symmetric(
          horizontal: 10, vertical: 5),

      decoration: BoxDecoration(
        color: badgeColor.withOpacity(.1),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [

          Icon(icon, size: 14, color: badgeColor),

          const SizedBox(width: 5),

          Text(
            status.toUpperCase(),

            style: TextStyle(
              color: badgeColor,
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: .5,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {

    final months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];

    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  void _showCancelDialog(
      BuildContext context, int orderId) {

    final color = Theme.of(context).colorScheme;

    showDialog(

      context: context,

      builder: (_) => AlertDialog(

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        title: const Text("Cancel Order?"),

        content: const Text(
          "Are you sure you want to cancel this order? This action cannot be undone.",
        ),

        actions: [

          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Keep Order"),
          ),

          ElevatedButton(

            style: ElevatedButton.styleFrom(
              backgroundColor: color.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),

            onPressed: () async {

              Navigator.pop(context);

              await context
                  .read<OrderViewModel>()
                  .cancelOrder(orderId);

              if (mounted) {

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Order cancelled successfully"),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },

            child: const Text(
              "Yes, Cancel",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}