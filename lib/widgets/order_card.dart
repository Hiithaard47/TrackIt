import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/database_service.dart';
import '../screens/add_order_screen.dart';

class OrderCard extends StatefulWidget {
  final Order order;

  const OrderCard({super.key, required this.order});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  // We split the animation into two phases now
  bool _isFading = false;
  bool _isShrinking = false;

  Future<void> _showCancelDialog(BuildContext context, Order order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: Text('Are you sure you want to cancel the order for ${order.customerName}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, keep it', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel Order'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _runCompletionAnimation(() async {
        order.status = OrderStatus.cancelled;
        await DatabaseService().saveOrder(order);
      });
    }
  }

  // A reusable engine for our new 3-step animation
  Future<void> _runCompletionAnimation(Future<void> Function() onComplete) async {
    // 1. Fade out the card
    setState(() => _isFading = true);
    await Future.delayed(const Duration(milliseconds: 200));

    // 2. Smoothly shrink the height to pull the other cards up
    setState(() => _isShrinking = true);
    await Future.delayed(const Duration(milliseconds: 300));

    // 3. Save to database (which removes it from the list)
    await onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final order = widget.order;

    // THE MAGIC: AnimatedSize automatically animates when its child changes height
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter, // Pulls the bottom cards upward smoothly
      child: _isShrinking
          ? const SizedBox(width: double.infinity, height: 0) // Phase 2: Collapse height to 0
          : AnimatedOpacity(
        opacity: _isFading ? 0.0 : 1.0, // Phase 1: Fade to invisible
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 2,
          color: Colors.orange.shade50,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              if (order.status == OrderStatus.pending) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddOrderScreen(existingOrder: order),
                  ),
                );
              }
            },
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
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          timeFormat.format(order.pickupTime),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total: ${order.totalAmount.toStringAsFixed(2)} AED',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          if (order.status == OrderStatus.pending)
                            IconButton(
                              icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                              tooltip: 'Cancel Order',
                              // Disable buttons if the animation is currently running
                              onPressed: _isFading ? null : () => _showCancelDialog(context, order),
                            ),
                          IconButton(
                            icon: const Icon(Icons.copy, color: Colors.blue),
                            tooltip: 'Copy Bill',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: order.generateWhatsAppBill()));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Bill copied for WhatsApp! ✅')),
                              );
                            },
                          ),
                          const SizedBox(width: 4),
                          if (order.status == OrderStatus.pending)
                            ElevatedButton.icon(
                              onPressed: _isFading
                                  ? null
                                  : () {
                                HapticFeedback.mediumImpact();HapticFeedback.mediumImpact();
                                _runCompletionAnimation(() async {
                                  order.status = OrderStatus.completed;
                                  await DatabaseService().saveOrder(order);
                                });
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
        ),
      ),
    );
  }
}