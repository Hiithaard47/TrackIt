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
  final _formKey = GlobalKey<FormState>();

  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();
  DateTime _pickupTime = DateTime.now().add(const Duration(hours: 1));
  List<MenuItem> _menu = [];
  Map<String, int> _quantities = {};

  @override
  void initState() {
    super.initState();
    _menu = _dbService.getMenuItems();

    if (widget.existingOrder != null) {
      _nameController.text = widget.existingOrder!.customerName;
      _pickupTime = widget.existingOrder!.pickupTime;

      for (var item in widget.existingOrder!.items) {
        _quantities[item.menuItem.id] = item.quantity;
      }
    }
  }

  void _saveOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    List<OrderItem> items = [];
    for (var menuItem in _menu) {
      final quantity = _quantities[menuItem.id] ?? 0;
      if (quantity > 0) {
        items.add(OrderItem(menuItem: menuItem, quantity: quantity));
      }
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one dish! 🍲', style: TextStyle(fontSize: 16)),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final isEditing = widget.existingOrder != null;
    final savedOrder = Order(
      id: isEditing ? widget.existingOrder!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      customerName: _nameController.text,
      pickupTime: _pickupTime,
      items: items,
      status: isEditing ? widget.existingOrder!.status : OrderStatus.pending,
    );

    await _dbService.saveOrder(savedOrder);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingOrder != null ? 'Edit Order' : 'New Order'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // customer info
            Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.white,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Customer Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    // The red warning logic
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Customer name cannot be empty';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.grey),
                      const SizedBox(width: 8),
                      const Text('Pickup Time:', style: TextStyle(fontSize: 16)),
                      const Spacer(),
                      TextButton(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(_pickupTime),
                          );
                          if (time != null) {
                            setState(() {
                              _pickupTime = DateTime(
                                _pickupTime.year,
                                _pickupTime.month,
                                _pickupTime.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        },
                        child: Text(
                          TimeOfDay.fromDateTime(_pickupTime).format(context),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Divider(height: 1, thickness: 1),

            // DISH CARDS SECTION
            Expanded(
              child: Container(
                color: Colors.grey.shade50,
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _menu.length,
                  itemBuilder: (context, index) {
                    final item = _menu[index];
                    final quantity = _quantities[item.id] ?? 0;
                    final isSelected = quantity > 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: isSelected ? 3 : 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          // highlight the border if selected
                          color: isSelected ? Colors.orange : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            // dish details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.orange.shade900 : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.basePrice.toStringAsFixed(2)} AED per ${item.unitType}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),

                            // quantity input
                            SizedBox(
                              width: 100,
                              child: TextFormField(
                                initialValue: isSelected ? quantity.toString() : '',
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                decoration: InputDecoration(
                                  labelText: 'Qty (${item.unitType})',
                                  labelStyle: TextStyle(fontSize: 12, color: isSelected ? Colors.orange : Colors.grey),
                                  filled: true,
                                  // tint the box orange if selected
                                  fillColor: isSelected ? Colors.orange.shade50 : Colors.white,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: isSelected ? Colors.orange.shade200 : Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: Colors.orange, width: 2),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    _quantities[item.id] = int.tryParse(val) ?? 0;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: _saveOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Save Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}