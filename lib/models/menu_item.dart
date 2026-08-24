import 'package:hive/hive.dart';

part 'menu_item.g.dart';

@HiveType(typeId: 0)
class MenuItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double basePrice; // e.g., 12 AED

  @HiveField(3)
  final int baseQuantity; // e.g., 3 (pcs) or 250 (gms)

  @HiveField(4)
  final String unitType; // 'pcs' or 'gms'

  MenuItem({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.baseQuantity,
    required this.unitType,
  });

  // THE ENGINE: This automatically calculates the exact cost of 1 piece or 1 gram!
  double get perUnitPrice => basePrice / baseQuantity;
}