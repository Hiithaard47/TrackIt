import 'add_order_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/order.dart';
import '../models/menu_item.dart';
import '../widgets/order_card.dart';
import '../services/database_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Orders"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<Box<Order>>(
        valueListenable: Hive.box<Order>('orders').listenable(),
        builder: (context, box, _) {
          final allOrders = box.values.toList();
          final now = DateTime.now();

          // orders for today
          final todayOrders = allOrders.where((order) =>
          order.pickupTime.year == now.year &&
              order.pickupTime.month == now.month &&
              order.pickupTime.day == now.day
          ).toList();

          final pendingToday = todayOrders.where((o) => o.status == OrderStatus.pending).length;
          final completedToday = todayOrders.where((o) => o.status == OrderStatus.completed).length;

          // filter list to show only pending orders
          final pendingOrders = allOrders.where((order) => order.status == OrderStatus.pending).toList();
          pendingOrders.sort((a, b) => a.pickupTime.compareTo(b.pickupTime)); // Oldest first

          return Column(
            children: [
              // daily dashboard
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                color: Colors.orange.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.pending_actions, color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Text('Pending Today: $pendingToday', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Text('Done Today: $completedToday', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),

              // order list
              Expanded(
                child: pendingOrders.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // A large, soft-colored icon representing a clean kitchen
                      Icon(
                        Icons.restaurant_menu,
                        size: 100,
                        color: Colors.orange.shade200,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "You're all caught up!",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Take a break or add a new order.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  itemCount: pendingOrders.length,
                  itemBuilder: (context, index) {
                    final order = pendingOrders[index];
                    return OrderCard(
                      key: ValueKey(order.id),
                      order: order,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddOrderScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Order'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
    );
  }
}

//   // Dummy Data for UI testing
//   List get _dummyOrders {
//     final paneer = MenuItem(id: '1', name: 'Paneer Tikka Masala', price: 25);
//     final roti = MenuItem(id: '2', name: 'Butter Roti', price: 2);
//     final dal = MenuItem(id: '3', name: 'Dal Makhani', price: 18);
//
//     return [
//       Order(
//         id: 'o1',
//         customerName: 'Rahul Sharma',
//         pickupTime: DateTime.now().add(const Duration(hours: 1)),
//         items: [
//           OrderItem(menuItem: paneer, quantity: 1),
//           OrderItem(menuItem: roti, quantity: 4),
//         ],
//       ),
//       Order(
//         id: 'o2',
//         customerName: 'Aarti Patel',
//         pickupTime: DateTime.now().add(const Duration(hours: 2, minutes: 30)),
//         items: [
//           OrderItem(menuItem: dal, quantity: 2),
//           OrderItem(menuItem: roti, quantity: 8),
//         ],
//       ),
//     ];
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final orders = _dummyOrders;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Today's Orders"),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//       ),
//       body: ListView.builder(
//         itemCount: orders.length,
//         itemBuilder: (context, index) {
//           return OrderCard(order: orders[index]);
//         },
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {
//         },
//         icon: const Icon(Icons.add),
//         label: const Text('New Order'),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//       ),
//     );
//   }
// }