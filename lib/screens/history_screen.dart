import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/order.dart';
import '../widgets/order_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History & Revenue'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<Box<Order>>(
        valueListenable: Hive.box<Order>('orders').listenable(),
        builder: (context, box, _) {
          final allOrders = box.values.toList();

          // 1. FILTER: Keep only Completed orders
          final completedOrders = allOrders.where((order) => order.status == OrderStatus.completed).toList();

          // 2. SORT: Put the newest orders at the top (b compared to a)
          completedOrders.sort((a, b) => b.pickupTime.compareTo(a.pickupTime));

          // 3. MATH ENGINE: Loop through completed orders and add up the totals
          // .fold starts at 0.0, and adds each order's total to the running sum
          final totalRevenue = completedOrders.fold(0.0, (sum, order) => sum + order.totalAmount);

          return Column(
            children: [
              // ANALYTICS HEADER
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

              // HISTORY LIST
              Expanded(
                child: completedOrders.isEmpty
                    ? const Center(child: Text('No completed orders yet.', style: TextStyle(fontSize: 18, color: Colors.grey)))
                    : ListView.builder(
                  itemCount: completedOrders.length,
                  itemBuilder: (context, index) {
                    return OrderCard(order: completedOrders[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}