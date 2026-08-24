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
    final order = widget.order;

    return AnimatedOpacity(
      opacity: _isCompleting ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 2,
        color: Colors.orange.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

                      // only show "done" button is still unpressed
                      if (order.status == OrderStatus.pending)
                        ElevatedButton.icon(
                          onPressed: _isCompleting ? null : () async {
                            setState(() {
                              _isCompleting = true;
                            });
                            await Future.delayed(const Duration(milliseconds: 350));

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