import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/menu_item.dart';
import '../services/database_service.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _showAddItemForm(BuildContext context) {
    final dbService = DatabaseService();
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final priceController = TextEditingController();
    String unitType = 'pcs'; // Default dropdown value

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        // StatefulBuilder is required here so the dropdown can update visually when tapped
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24, left: 24, right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Add New Dish', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Dish Name (e.g., Aloo Paratha)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),

                // ROW: Base Quantity on left, ChoiceChips on right
                Row(
                  children: [
                    // Expanded makes the text field take up all remaining space
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Base Qty',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // The new Side-by-Side Toggle for 'pcs'
                    ChoiceChip(
                      label: const Text('pcs'),
                      selected: unitType == 'pcs',
                      showCheckmark: false,
                      selectedColor: Colors.orange, // Highlight color
                      labelStyle: TextStyle(
                        // Turns text white when selected, black when not
                        color: unitType == 'pcs' ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        // setModalState instantly redraws the popup to show the new highlight
                        if (selected) setModalState(() => unitType = 'pcs');
                      },
                    ),
                    const SizedBox(width: 8),

                    // The new Side-by-Side Toggle for 'gms'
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

                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price for Base Quantity (AED)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.isNotEmpty &&
                            priceController.text.isNotEmpty &&
                            quantityController.text.isNotEmpty) {

                          final newItem = MenuItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            name: nameController.text,
                            basePrice: double.parse(priceController.text),
                            baseQuantity: int.parse(quantityController.text),
                            unitType: unitType,
                          );

                          await dbService.saveMenuItem(newItem);
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                      child: const Text('Save Dish', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Menu'), backgroundColor: Colors.orange, foregroundColor: Colors.white),
      body: ValueListenableBuilder<Box<MenuItem>>(
        valueListenable: Hive.box<MenuItem>('menu_items').listenable(),
        builder: (context, box, _) {
          final items = box.values.toList();
          if (items.isEmpty) return const Center(child: Text('Your menu is empty. Add some dishes!', style: TextStyle(fontSize: 18, color: Colors.grey)));

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.name, style: const TextStyle(fontSize: 20)),
                subtitle: Text('${item.baseQuantity} ${item.unitType} • ${item.basePrice} AED', style: const TextStyle(fontSize: 16)),
                trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => box.delete(item.id)),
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