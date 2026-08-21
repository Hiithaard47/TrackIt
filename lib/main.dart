import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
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