import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/menu_item.dart';
import '../widgets/order_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Dummy Data strictly for UI testing
  List get _dummyOrders {
    final paneer = MenuItem(id: '1', name: 'Paneer Tikka Masala', price: 250);
    final roti = MenuItem(id: '2', name: 'Butter Roti', price: 20);
    final dal = MenuItem(id: '3', name: 'Dal Makhani', price: 180);

    return [
      Order(
        id: 'o1',
        customerName: 'Rahul Sharma',
        pickupTime: DateTime.now().add(const Duration(hours: 1)),
        items: [
          OrderItem(menuItem: paneer, quantity: 1),
          OrderItem(menuItem: roti, quantity: 4),
        ],
      ),
      Order(
        id: 'o2',
        customerName: 'Aarti Patel',
        pickupTime: DateTime.now().add(const Duration(hours: 2, minutes: 30)),
        items: [
          OrderItem(menuItem: dal, quantity: 2),
          OrderItem(menuItem: roti, quantity: 8),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final orders = _dummyOrders;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Orders"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          return OrderCard(order: orders[index]);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // We'll build the 'Add Order' screen next
        },
        icon: const Icon(Icons.add),
        label: const Text('New Order'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
    );
  }
}