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
          final orders = box.values.toList();

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'No orders yet for today!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return OrderCard(order: orders[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final newItem = MenuItem(
            id: 'm1',
            name: 'Dal Bati Churma',
            price: 300,
          );

          final newOrder = Order(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            customerName: 'Aarti Patel',
            pickupTime: DateTime.now().add(const Duration(hours: 2)),
            items: [OrderItem(menuItem: newItem, quantity: 2)],
          );

          await dbService.saveOrder(newOrder);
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
//     final paneer = MenuItem(id: '1', name: 'Paneer Tikka Masala', price: 250);
//     final roti = MenuItem(id: '2', name: 'Butter Roti', price: 20);
//     final dal = MenuItem(id: '3', name: 'Dal Makhani', price: 180);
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
//           // We'll build the 'Add Order' screen next
//         },
//         icon: const Icon(Icons.add),
//         label: const Text('New Order'),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//       ),
//     );
//   }
// }