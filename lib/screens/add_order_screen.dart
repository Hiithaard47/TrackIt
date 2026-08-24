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

  List<MenuItem> _menu = [];
  final Map<String, int> _quantities = {};

  @override
  void initState() {
    super.initState();
    _menu = _dbService.getMenuItems();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_pickupTime),
    );
    if (picked != null) {
      setState(() {
        _pickupTime = DateTime(_pickupTime.year, _pickupTime.month, _pickupTime.day, picked.hour, picked.minute);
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
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Order'), backgroundColor: Colors.orange, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Customer Name', border: OutlineInputBorder()),
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _selectTime,
                icon: const Icon(Icons.access_time),
                label: Text('Pickup: ${_pickupTime.hour}:${_pickupTime.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 18)),
              ),
            ),
            const Divider(height: 32),

            Expanded(
              child: ListView.builder(
                itemCount: _menu.length,
                itemBuilder: (context, index) {
                  final item = _menu[index];

                  return ListTile(
                    title: Text(item.name, style: const TextStyle(fontSize: 20)),
                    subtitle: Text('${item.baseQuantity} ${item.unitType} • ${item.basePrice} AED', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    // Replaced the +/- buttons with a fast text input!
                    trailing: SizedBox(
                      width: 100,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: item.unitType, // Prompts her to type pcs or gms
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onChanged: (val) {
                          setState(() {
                            // If she deletes the text, it defaults back to 0
                            _quantities[item.id] = int.tryParse(val) ?? 0;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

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