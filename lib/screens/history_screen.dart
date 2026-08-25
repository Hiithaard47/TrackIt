import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/order.dart';
import '../widgets/order_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  // THE EXPORT ENGINE: Formats the data and opens the Android share sheet
  void _exportLedger(List<Order> orders, double totalRevenue) {
    if (orders.isEmpty) {
      return; // Do nothing if there's no data to share
    }

    StringBuffer report = StringBuffer();
    report.writeln("📊 *Indian Homemade Khaana - Ledger*");
    report.writeln("Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}");
    report.writeln("Total Revenue: ${totalRevenue.toStringAsFixed(2)} AED");
    report.writeln("Orders Completed: ${orders.length}");
    report.writeln("-------------------");

    for (var order in orders) {
      report.writeln("👤 ${order.customerName} - ${order.totalAmount.toStringAsFixed(2)} AED");
    }

    // This triggers the native pop-up at the bottom of the screen!
    Share.share(report.toString(), subject: 'Khaana Ledger Backup');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<Order>>(
      valueListenable: Hive.box<Order>('orders').listenable(),
      builder: (context, box, _) {
        final allOrders = box.values.toList();
        final completedOrders = allOrders.where((order) => order.status == OrderStatus.completed).toList();
        completedOrders.sort((a, b) => b.pickupTime.compareTo(a.pickupTime));
        final totalRevenue = completedOrders.fold(0.0, (sum, order) => sum + order.totalAmount);

        return Scaffold(
          appBar: AppBar(
            title: const Text('History & Revenue'),
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            actions: [
              // THE EXPORT BUTTON
              IconButton(
                icon: const Icon(Icons.ios_share),
                tooltip: 'Export Ledger',
                onPressed: () => _exportLedger(completedOrders, totalRevenue),
              ),
            ],
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.orange.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Total Revenue', style: TextStyle(fontSize: 16, color: Colors.grey)),
                        Text('${totalRevenue.toStringAsFixed(2)} AED', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Orders Completed', style: TextStyle(fontSize: 16, color: Colors.grey)),
                        Text('${completedOrders.length}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange)),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),
              Expanded(
                child: completedOrders.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // A large, soft-colored icon representing a clean kitchen
                          Icon(
                            Icons.receipt_long,
                            size: 100,
                            color: Colors.orange.shade200,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "No orders yet",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Take a break or add a new order!',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.builder(
                  itemCount: completedOrders.length,
                  itemBuilder: (context, index) {
                    return OrderCard(order: completedOrders[index]);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}