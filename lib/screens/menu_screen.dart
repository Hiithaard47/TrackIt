import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/menu_item.dart';
import '../services/database_service.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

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
                top: 24, left: 16, right: 16, // slightly reduced padding to fit 'ml'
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
                          flex: 2,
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
                        const SizedBox(width: 8),

                        // NEW: Added 'ml' unit chip and safely spaced them
                        Expanded(
                          flex: 3,
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            alignment: WrapAlignment.end,
                            children: [
                              ChoiceChip(
                                label: const Text('pcs'),
                                selected: unitType == 'pcs',
                                showCheckmark: false,
                                selectedColor: Colors.orange,
                                labelStyle: TextStyle(color: unitType == 'pcs' ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                                onSelected: (s) { if (s) setModalState(() => unitType = 'pcs'); },
                              ),
                              ChoiceChip(
                                label: const Text('gms'),
                                selected: unitType == 'gms',
                                showCheckmark: false,
                                selectedColor: Colors.orange,
                                labelStyle: TextStyle(color: unitType == 'gms' ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                                onSelected: (s) { if (s) setModalState(() => unitType = 'gms'); },
                              ),
                              ChoiceChip(
                                label: const Text('ml'),
                                selected: unitType == 'ml',
                                showCheckmark: false,
                                selectedColor: Colors.orange,
                                labelStyle: TextStyle(color: unitType == 'ml' ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                                onSelected: (s) { if (s) setModalState(() => unitType = 'ml'); },
                              ),
                            ],
                          ),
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
                  // NEW: Updated hint to include ml
                  'Paste AI-formatted menu here:\nFormat: Dish Name | Qty | Unit (pcs, gms, ml) | Price',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: textController,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Aloo Paratha | 1 | pcs | 12.00\nMilk Tea | 250 | ml | 10.00',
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

                  if (existingNames.contains(name.toLowerCase())) {
                    skippedCount++;
                    continue;
                  }

                  final qty = int.tryParse(qtyStr);
                  final price = double.tryParse(priceStr);

                  // NEW: Now allows 'ml'
                  if (qty == null || price == null || (unit != 'pcs' && unit != 'gms' && unit != 'ml')) {
                    errorCount++;
                    continue;
                  }

                  final newItem = MenuItem(
                    id: '${DateTime.now().microsecondsSinceEpoch}_$addedCount',
                    name: name,
                    baseQuantity: qty,
                    unitType: unit,
                    basePrice: price,
                  );

                  await dbService.saveMenuItem(newItem);
                  existingNames.add(name.toLowerCase());
                  addedCount++;
                }

                if (context.mounted) {
                  Navigator.pop(context);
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
          IconButton(
            icon: const Icon(Icons.paste),
            tooltip: 'Bulk Import',
            onPressed: () => _showBulkImportDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // NEW: The Search Bar!
          Padding(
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
                contentPadding: const EdgeInsets.symmetric(vertical: 0), // Keeps it slim
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),

          Expanded(
            child: ValueListenableBuilder<Box<MenuItem>>(
              valueListenable: Hive.box<MenuItem>('menu_items').listenable(),
              builder: (context, box, _) {
                final allItems = box.values.toList();

                // NEW: Filter the list based on the search query
                final items = _searchQuery.isEmpty
                    ? allItems
                    : allItems.where((item) => item.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

                if (allItems.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, size: 100, color: Colors.orange.shade200),
                        const SizedBox(height: 24),
                        Text('Your menu is empty!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                        const SizedBox(height: 8),
                        Text('Tap "Add Dish" or bulk import to get started.', style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
                      ],
                    ),
                  );
                }

                // NEW: A Column to hold both the counter and the list
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // THE COUNTER
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Text(
                        _searchQuery.isEmpty
                            ? 'Total dishes: ${items.length}'
                            : 'Found ${items.length} results',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),

                    // THE LIST OR "NOT FOUND" MESSAGE
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                        child: Text('No dishes found for "$_searchQuery"', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                      )
                          : ListView.builder(
                        padding: const EdgeInsets.only(left: 12, right: 12, bottom: 80), // Added bottom padding so the FAB doesn't hide the last item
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
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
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