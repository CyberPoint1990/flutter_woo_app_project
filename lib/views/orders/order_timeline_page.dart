import 'package:flutter/material.dart';
import '../../models/order_model.dart';

class OrderTimelinePage extends StatelessWidget {
  final OrderModel order;

  const OrderTimelinePage({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final color = theme.colorScheme;

    final steps = [
      "pending",
      "processing",
      "shipped",
      "out_for_delivery",
      "completed"
    ];

    int currentStep = steps.indexOf(order.status);
    if (currentStep == -1) currentStep = 0;

    return Scaffold(
      backgroundColor: color.surface,

      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        // backgroundColor: color.surface,
        // foregroundColor: color.onSurface,

        title: const Text(
          "Track Order",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.help_outline, size: 20),
          ),
        ],
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),

        child: Column(
          children: [

            /// HEADER
            _buildHeaderCard(context, color),

            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 30, vertical: 20),

              child: Column(
                children: [

                  _buildTimelineStep(
                    context,
                    "Order Placed",
                    "We have received your order",
                    currentStep >= 0,
                    currentStep > 0,
                  ),

                  _buildTimelineStep(
                    context,
                    "Processing",
                    "Your order is being prepared",
                    currentStep >= 1,
                    currentStep > 1,
                  ),

                  _buildTimelineStep(
                    context,
                    "Shipped",
                    "Item has been handed to courier",
                    currentStep >= 2,
                    currentStep > 2,
                  ),

                  _buildTimelineStep(
                    context,
                    "Out for Delivery",
                    "Our boy is on the way",
                    currentStep >= 3,
                    currentStep > 3,
                  ),

                  _buildTimelineStep(
                    context,
                    "Delivered",
                    "Enjoy your purchase!",
                    currentStep >= 4,
                    false,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// HEADER CARD
  Widget _buildHeaderCard(
      BuildContext context, ColorScheme color) {

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.all(20),

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(

        gradient: LinearGradient(
          colors: [
            color.primary,
            color.primaryContainer
          ],
        ),

        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color: color.primary.withOpacity(.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [

              Text(
                "Order ID: #${order.id}",
                style: TextStyle(
                  color: color.onPrimary.withOpacity(.8),
                  fontSize: 14,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),

                decoration: BoxDecoration(
                  color: color.onPrimary.withOpacity(.15),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  order.status.toUpperCase(),

                  style: TextStyle(
                    color: color.onPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            ],
          ),

          const SizedBox(height: 15),

          Text(
            "₹${order.total.toStringAsFixed(2)}",

            style: TextStyle(
              color: color.onPrimary,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            "Expected Delivery: 24th Oct",

            style: TextStyle(
              color: color.onPrimary.withOpacity(.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// TIMELINE STEP
  Widget _buildTimelineStep(
    BuildContext context,
    String title,
    String subtitle,
    bool isTick,
    bool isLineActive, {
    bool isLast = false,
  }) {

    final color = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Column(
          children: [

            /// NODE
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),

              width: 30,
              height: 30,

              decoration: BoxDecoration(

                color: isTick
                    ? color.primary
                    : color.surface,

                shape: BoxShape.circle,

                border: Border.all(
                  color: isTick
                      ? color.primary
                      : color.outline,
                  width: 2,
                ),

                boxShadow: isTick
                    ? [
                        BoxShadow(
                          color:
                              color.primary.withOpacity(.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : [],
              ),

              child: isTick
                  ? Icon(
                      Icons.check,
                      size: 18,
                      color: color.onPrimary,
                    )
                  : null,
            ),

            /// LINE
            if (!isLast)

              Container(
                width: 3,
                height: 60,
                color: color.outlineVariant,

                child: FractionallySizedBox(
                  alignment: Alignment.topCenter,
                  heightFactor:
                      isLineActive ? 1 : 0,

                  child: Container(
                    color: color.primary,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(width: 20),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              Text(
                title,

                style: TextStyle(
                  fontSize: 16,

                  fontWeight: isTick
                      ? FontWeight.bold
                      : FontWeight.w500,

                  color: isTick
                      ? color.onSurface
                      : color.outline,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,

                style: TextStyle(
                  fontSize: 13,
                  color: color.outline,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}