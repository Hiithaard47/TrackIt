import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'screens/home_screen.dart';
import 'models/menu_item.dart';
import 'models/order.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(MenuItemAdapter());
  Hive.registerAdapter(OrderStatusAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  Hive.registerAdapter(OrderAdapter());

  await Hive.openBox<MenuItem>('menuItems');
  await Hive.openBox<Order>('orders');

  runApp(const IndianKhaanaApp());
}

class IndianKhaanaApp extends StatelessWidget {
  const IndianKhaanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indian Homemade Khaana',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Using a warm, food-friendly orange as a base seed color
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}