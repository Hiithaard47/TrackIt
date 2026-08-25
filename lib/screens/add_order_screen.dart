import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/menu_item.dart';
import '../services/database_service.dart';

class AddOrderScreen extends StatefulWidget {
  final Order? existingOrder;

  const AddOrderScreen({super.key, this.existingOrder});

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

    // pre-fill all fields if editing an existing order
    if (widget.existingOrder != null) {
      _nameController.text = widget.existingOrder!.customerName;
      _pickupTime = widget.existingOrder!.pickupTime;

      for (var item in widget.existingOrder!.items) {
        _quantities[item.menuItem.id] = item.quantity;
      }
    }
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

    // check if in editing mode
    final isEditing = widget.existingOrder != null;

    final savedOrder = Order(
      // keep the same id if editing
      id: isEditing ? widget.existingOrder!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      customerName: _nameController.text,
      pickupTime: _pickupTime,
      items: items,
      // keep the same status
      status: isEditing ? widget.existingOrder!.status : OrderStatus.pending,
    );

    await _dbService.saveOrder(savedOrder);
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
                    trailing: SizedBox(
                      width: 100,
                      child: TextFormField(
                        // grab pre-filled quantity or leave blank if 0
                        initialValue: _quantities[item.id] != null && _quantities[item.id]! > 0
                            ? _quantities[item.id].toString()
                            : '',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: item.unitType,
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onChanged: (val) {
                          setState(() {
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