import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/menu_item.dart';
import '../services/database_service.dart';

class AddOrderScreen extends StatefulWidget {
  const AddOrderScreen({super.key});

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final _dbService = DatabaseService();

  final _nameController = TextEditingController();

  DateTime _pickupTime = DateTime.now().add(const Duration(hours: 1));

  final List<MenuItem> _menu = [
    MenuItem(id: '1', name: 'Paneer Sabzi', price: 200),
    MenuItem(id: '2', name: 'Dal Makhani', price: 150),
    MenuItem(id: '3', name: 'Butter Roti', price: 15),
  ];

  final Map<String, int> _quantities = {};

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_pickupTime),
    );
    if (picked != null) {

      setState(() {
        _pickupTime = DateTime(
          _pickupTime.year, _pickupTime.month, _pickupTime.day,
          picked.hour, picked.minute,
        );
      });
    }
  }

  void _saveOrder() async {
    if (_nameController.text.isEmpty) return;

    List<OrderItem> items = [];

    for (var menuItem in _menu) {
      final quantity = _quantities[menuItem.id] ?? 0;
      if (quantity > 0) {
        items.add(OrderItem(menuItem: menuItem, quantity: quantity));
      }
    }

    if (items.isEmpty) return;

    final newOrder = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      customerName: _nameController.text,
      pickupTime: _pickupTime,
      items: items,
    );

    await _dbService.saveOrder(newOrder);

    // go back to the home screen once saved
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Order'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // customer name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 16),

            // pickup time button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _selectTime,
                icon: const Icon(Icons.access_time),
                label: Text(
                  'Pickup: ${_pickupTime.hour}:${_pickupTime.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const Divider(height: 32),

            // menu list
            Expanded(
              child: ListView.builder(
                itemCount: _menu.length,
                itemBuilder: (context, index) {
                  final item = _menu[index];
                  final count = _quantities[item.id] ?? 0;

                  return ListTile(
                    title: Text(item.name, style: const TextStyle(fontSize: 20)),
                    subtitle: Text('₹${item.price}', style: const TextStyle(fontSize: 16)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // minus button
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, size: 36, color: Colors.red),
                          onPressed: () => setState(() {
                            if (count > 0) _quantities[item.id] = count - 1;
                          }),
                        ),
                        // quantity
                        Text('$count', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        // PLUS BUTTON
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, size: 36, color: Colors.green),
                          onPressed: () => setState(() {
                            _quantities[item.id] = count + 1;
                          }),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // save button
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                onPressed: _saveOrder,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600),
                child: const Text('Save Order', style: TextStyle(fontSize: 22, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}