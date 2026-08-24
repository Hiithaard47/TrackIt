import 'package:hive_flutter/hive_flutter.dart';
import '../models/order.dart';
import '../models/menu_item.dart';

class DatabaseService {
  final Box<Order> _orderBox = Hive.box<Order>('orders');
  final Box<MenuItem> _menuBox = Hive.box<MenuItem>('menu_items');

  List<Order> getOrders() {
    return _orderBox.values.toList();
  }

  Future<void> saveOrder(Order order) async {
    await _orderBox.put(order.id, order);
  }

  List<MenuItem> getMenuItems() {
    return _menuBox.values.toList();
  }

  Future<void> saveMenuItem(MenuItem item) async {
    await _menuBox.put(item.id, item);
  }

  Future<void> deleteMenuItem(String id) async {
    await _menuBox.delete(id);
  }
}