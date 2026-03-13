import 'package:flutter/material.dart';

class OrderTrackingTimeline extends StatelessWidget {
  final String currentStatus;

  const OrderTrackingTimeline({
    super.key,
    required this.currentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      "pending",
      "confirmed",
      "shipped",
      "out_for_delivery",
      "delivered"
    ];

    int currentIndex = steps.indexOf(currentStatus);

    return Column(
      children: List.generate(steps.length, (index) {
        final isCompleted = index <= currentIndex;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor:
                      isCompleted ? Colors.green : Colors.grey[300],
                  child: isCompleted
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
                if (index != steps.length - 1)
                  Container(
                    height: 50,
                    width: 2,
                    color:
                        isCompleted ? Colors.green : Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                steps[index].replaceAll("_", " ").toUpperCase(),
                style: TextStyle(
                  fontWeight:
                      isCompleted ? FontWeight.bold : FontWeight.w400,
                  color:
                      isCompleted ? Colors.black : Colors.grey,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}