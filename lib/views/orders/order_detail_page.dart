import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../viewmodels/order_viewmodel.dart';
import 'order_timeline_page.dart';

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;

  const OrderDetailPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Order #${order.id}"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// ORDER SUMMARY
          _orderSummary(context),

          const SizedBox(height: 16),

          /// PRODUCTS
          _productList(context),

          const SizedBox(height: 16),

          /// TRACK BUTTON
          ElevatedButton.icon(
            icon: const Icon(Icons.local_shipping),
            label: const Text("Track Order"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderTimelinePage(order: order),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          /// SHIPPING ADDRESS
          _shippingSection(),

          const SizedBox(height: 16),

          /// PAYMENT METHOD
          _paymentSection(),

          const SizedBox(height: 20),

          /// ACTION BUTTONS
          _actionButtons(context),
        ],
      ),
    );
  }

  /// ORDER SUMMARY
  Widget _orderSummary(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Order Summary",
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Order ID"),
                Text("#${order.id}"),
              ],
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Status"),
                Text(order.status.toUpperCase()),
              ],
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total"),
                Text(
                  "₹${order.total.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// PRODUCT LIST
  Widget _productList(BuildContext context) {
    return Card(
      child: Column(
        children: order.items.map((item) {
          return ListTile(
            leading: Image.network(
              item.image ?? "",
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported),
            ),
            title: Text(item.productName),
            subtitle: Text("Qty: ${item.quantity}"),
            trailing: Text("₹${item.price}"),
          );
        }).toList(),
      ),
    );
  }

  /// SHIPPING SECTION
  Widget _shippingSection() {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.location_on),
        title: Text("Shipping Address"),
        subtitle: Text(
          "Praveen Kumar\nNew Delhi\nDelhi 110001\nIndia",
        ),
      ),
    );
  }

  /// PAYMENT SECTION
  Widget _paymentSection() {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.payment),
        title: Text("Payment Method"),
        subtitle: Text("Cash on Delivery"),
      ),
    );
  }

  /// ACTION BUTTONS
  Widget _actionButtons(BuildContext context) {
    final vm = context.read<OrderViewModel>();

    return Column(
      children: [

        /// CANCEL ORDER
        if (order.status == "pending" || order.status == "processing")
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () async {
                await vm.cancelOrder(order.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Order Cancelled")),
                );
              },
              child: const Text("Cancel Order"),
            ),
          ),

        const SizedBox(height: 10),

        /// RETURN REQUEST
        if (order.status == "completed")
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // call return API
              },
              child: const Text("Request Return"),
            ),
          ),

        const SizedBox(height: 10),

        /// DOWNLOAD INVOICE
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.download),
            label: const Text("Download Invoice"),
            onPressed: () {
              // open invoice URL
            },
          ),
        ),
      ],
    );
  }
}