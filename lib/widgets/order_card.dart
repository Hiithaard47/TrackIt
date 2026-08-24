import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/database_service.dart';

class OrderCard extends StatefulWidget {
  final Order order;

  const OrderCard({super.key, required this.order});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  // flag for order completion animation trigger
  bool _isCompleting = false;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final order = widget.order; // Access the order from the StatefulWidget

    // The Animator: It watches the _isCompleting variable
    return AnimatedOpacity(
      opacity: _isCompleting ? 0.0 : 1.0, // Fades to invisible if completing
      duration: const Duration(milliseconds: 350), // Takes 350ms to fade
      curve: Curves.easeOut, // Makes the fade look smooth and natural
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 2,
        color: Colors.orange.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header: customer name and time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.customerName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      timeFormat.format(order.pickupTime),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              // order items list
              ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity} ${item.menuItem.unitType} x ${item.menuItem.name}',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    Text(
                      '${item.itemTotal.toStringAsFixed(2)} AED',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              )),
              const Divider(height: 24),

              // footer: grand total, copy bill and done buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total: ${order.totalAmount.toStringAsFixed(2)} AED',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    children: [
                      // copy bill button
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: order.generateWhatsAppBill()));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Bill copied for WhatsApp! ✅')),
                          );
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy'),
                      ),

                      const SizedBox(width: 8),

                      // done button
                      ElevatedButton.icon(
                        // If it's already completing, disable the button so she can't double-tap
                        onPressed: _isCompleting ? null : () async {
                          // 1. Start the fade animation
                          setState(() {
                            _isCompleting = true;
                          });

                          // 2. Wait exactly 350ms for the animation to visually finish
                          await Future.delayed(const Duration(milliseconds: 350));

                          // 3. NOW update the database (which removes it from the list)
                          order.status = OrderStatus.completed;
                          await DatabaseService().saveOrder(order);
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Done'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}