import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/menu_item.dart';
import '../services/database_service.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _showAddItemForm(BuildContext context, {MenuItem? existingItem}) {
    final dbService = DatabaseService();
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: existingItem?.name ?? '');
    final quantityController = TextEditingController(text: existingItem?.baseQuantity.toString() ?? '');
    final priceController = TextEditingController(text: existingItem?.basePrice.toString() ?? '');
    String unitType = existingItem?.unitType ?? 'pcs';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24, left: 24, right: 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        existingItem != null ? 'Edit Dish' : 'Add New Dish',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Dish Name (e.g., Aloo Paratha)', border: OutlineInputBorder()),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Please enter a name';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Base Qty',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Required';
                              if (int.tryParse(value) == null) return 'Must be a whole number';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),

                        ChoiceChip(
                          label: const Text('pcs'),
                          selected: unitType == 'pcs',
                          showCheckmark: false,
                          selectedColor: Colors.orange,
                          labelStyle: TextStyle(
                            color: unitType == 'pcs' ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (selected) {
                            if (selected) setModalState(() => unitType = 'pcs');
                          },
                        ),
                        const SizedBox(width: 8),

                        ChoiceChip(
                          label: const Text('gms'),
                          selected: unitType == 'gms',
                          showCheckmark: false,
                          selectedColor: Colors.orange,
                          labelStyle: TextStyle(
                            color: unitType == 'gms' ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (selected) {
                            if (selected) setModalState(() => unitType = 'gms');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Price for Base Quantity (AED)', border: OutlineInputBorder()),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Required';
                        if (double.tryParse(value) == null) return 'Invalid price format';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final newItem = MenuItem(
                              id: existingItem?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                              name: nameController.text.trim(),
                              basePrice: double.parse(priceController.text.trim()),
                              baseQuantity: int.parse(quantityController.text.trim()),
                              unitType: unitType,
                            );

                            await dbService.saveMenuItem(newItem);
                            if (context.mounted) Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                        child: Text(
                            existingItem != null ? 'Save Changes' : 'Save Dish',
                            style: const TextStyle(fontSize: 18)
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Box<MenuItem> box, MenuItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Dish?'),
        content: Text('Are you sure you want to remove "${item.name}" from the menu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await box.delete(item.id);
    }
  }

  // NEW: The Bulk Import Engine
  void _showBulkImportDialog(BuildContext context) {
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Bulk Import Dishes'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Paste AI-formatted menu here:\nFormat: Dish Name | Qty | Unit | Price',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: textController,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Aloo Paratha | 1 | pcs | 12.00\nKhichdi | 500 | gms | 15.00',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = textController.text.trim();
                if (text.isEmpty) return;

                final lines = text.split('\n');
                int addedCount = 0;
                int skippedCount = 0;
                int errorCount = 0;

                final dbService = DatabaseService();
                final box = Hive.box<MenuItem>('menu_items');

                // Get a list of existing names in lowercase to prevent duplicates
                final existingNames = box.values.map((e) => e.name.toLowerCase().trim()).toSet();

                for (var line in lines) {
                  if (line.trim().isEmpty) continue;

                  final parts = line.split('|');
                  if (parts.length != 4) {
                    errorCount++;
                    continue;
                  }

                  final name = parts[0].trim();
                  final qtyStr = parts[1].trim();
                  final unit = parts[2].trim().toLowerCase();
                  final priceStr = parts[3].trim();

                  // Duplicate check
                  if (existingNames.contains(name.toLowerCase())) {
                    skippedCount++;
                    continue;
                  }

                  final qty = int.tryParse(qtyStr);
                  final price = double.tryParse(priceStr);

                  // Validate formatting
                  if (qty == null || price == null || (unit != 'pcs' && unit != 'gms')) {
                    errorCount++;
                    continue;
                  }

                  final newItem = MenuItem(
                    // Added loop count to ensure microsecond-level unique IDs
                    id: '${DateTime.now().microsecondsSinceEpoch}_$addedCount',
                    name: name,
                    baseQuantity: qty,
                    unitType: unit,
                    basePrice: price,
                  );

                  await dbService.saveMenuItem(newItem);
                  existingNames.add(name.toLowerCase()); // Protects against duplicates inside the text block itself
                  addedCount++;
                }

                if (context.mounted) {
                  Navigator.pop(context); // Close dialog
                  // Show results banner
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added: $addedCount | Skipped (Duplicates): $skippedCount | Errors: $errorCount'),
                      backgroundColor: errorCount > 0 ? Colors.orange.shade700 : Colors.green,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
              child: const Text('Import'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Menu'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          // NEW: The bulk import button
          IconButton(
            icon: const Icon(Icons.paste),
            tooltip: 'Bulk Import',
            onPressed: () => _showBulkImportDialog(context),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<MenuItem>>(
        valueListenable: Hive.box<MenuItem>('menu_items').listenable(),
        builder: (context, box, _) {
          final items = box.values.toList();
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_book, // A nice menu book icon
                    size: 100,
                    color: Colors.orange.shade200,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your menu is empty!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap "Add Dish" or bulk import to get started.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _showAddItemForm(context, existingItem: item),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    subtitle: Text('${item.baseQuantity} ${item.unitType} • ${item.basePrice.toStringAsFixed(2)} AED', style: const TextStyle(fontSize: 16)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _confirmDelete(context, box, item),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Dish'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
    );
  }
}