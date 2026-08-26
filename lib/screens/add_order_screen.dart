import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final TextEditingController _searchController = TextEditingController();

  DateTime _pickupTime = DateTime.now().add(const Duration(hours: 1));
  List<MenuItem> _allMenu = [];
  List<MenuItem> _originalOrder = []; // NEW: Remembers the exact database order
  Map<String, int> _quantities = {};
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _allMenu = _dbService.getMenuItems();
    _originalOrder = List.from(_allMenu); // Takes a snapshot of the insertion order

    if (widget.existingOrder != null) {
      _nameController.text = widget.existingOrder!.customerName;
      _pickupTime = widget.existingOrder!.pickupTime;

      for (var item in widget.existingOrder!.items) {
        _quantities[item.menuItem.id] = item.quantity;
      }
    }

    _sortMenu();
  }

  void _sortMenu() {
    _allMenu.sort((a, b) {
      final aQty = _quantities[a.id] ?? 0;
      final bQty = _quantities[b.id] ?? 0;
      final aSelected = aQty > 0;
      final bSelected = bQty > 0;

      // Rule 1: Selected items float to the top
      if (aSelected && !bSelected) return -1;
      if (!aSelected && bSelected) return 1;

      // Rule 2: Everything else stays in the exact order it was added to the menu
      return _originalOrder.indexOf(a).compareTo(_originalOrder.indexOf(b));
    });
  }

  List<MenuItem> get _filteredMenu {
    if (_searchQuery.isEmpty) return _allMenu;
    return _allMenu.where((item) => item.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  int get _totalItemsOrdered {
    return _quantities.values.where((qty) => qty > 0).length;
  }

  double get _totalBill {
    double total = 0.0;
    for (var item in _allMenu) {
      final qty = _quantities[item.id] ?? 0;
      if (qty > 0 && item.baseQuantity > 0) {
        total += (item.basePrice / item.baseQuantity) * qty;
      }
    }
    return total;
  }

  void _saveOrder() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    List<OrderItem> items = [];
    for (var menuItem in _allMenu) {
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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayMenu = _filteredMenu;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existingOrder != null ? 'Edit Order' : 'New Order'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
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

              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search menu...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.orange, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),

              const Divider(height: 1, thickness: 1),

              Expanded(
                child: Container(
                  color: Colors.grey.shade50,
                  child: displayMenu.isEmpty
                      ? Center(
                    child: Text(
                        _searchQuery.isEmpty ? 'Menu is empty.' : 'No dishes found for "$_searchQuery"',
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade600)
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: displayMenu.length,
                    itemBuilder: (context, index) {
                      final item = displayMenu[index];
                      final quantity = _quantities[item.id] ?? 0;
                      final isSelected = quantity > 0;

                      return Card(
                        key: ValueKey(item.id),
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: isSelected ? 3 : 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? Colors.orange : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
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

                              SizedBox(
                                width: 100,
                                child: Focus(
                                  onFocusChange: (hasFocus) {
                                    if (!hasFocus) {
                                      setState(() {
                                        _sortMenu();
                                      });
                                    }
                                  },
                                  child: TextFormField(
                                    initialValue: isSelected ? quantity.toString() : '',
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    decoration: InputDecoration(
                                      labelText: 'Qty (${item.unitType})',
                                      labelStyle: TextStyle(fontSize: 12, color: isSelected ? Colors.orange : Colors.grey),
                                      filled: true,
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
                                      HapticFeedback.lightImpact();
                                      setState(() {
                                        _quantities[item.id] = int.tryParse(val) ?? 0;
                                      });
                                    },
                                  ),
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
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  )
                ]
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_totalItemsOrdered ${_totalItemsOrdered == 1 ? 'dish' : 'dishes'} selected',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    Text(
                      '${_totalBill.toStringAsFixed(2)} AED',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}