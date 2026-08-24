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

          //show only orders that are pending and scheduled for today
          final activeOrders = allOrders.where((order) {
            final isToday = order.pickupTime.year == now.year &&
                order.pickupTime.month == now.month &&
                order.pickupTime.day == now.day;

            return order.status == OrderStatus.pending && isToday;
          }).toList();

          // earliest pickup at the top
          activeOrders.sort((a, b) => a.pickupTime.compareTo(b.pickupTime));

          if (activeOrders.isEmpty) {
            return const Center(
              child: Text(
                'No pending orders for today!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: activeOrders.length,
            itemBuilder: (context, index) {
              return OrderCard(order: activeOrders[index]);
            },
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