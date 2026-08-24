import 'package:hive/hive.dart';

part 'menu_item.g.dart';

@HiveType(typeId: 0)
class MenuItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double basePrice;

  @HiveField(3)
  final int baseQuantity;

  @HiveField(4)
  final String unitType;

  MenuItem({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.baseQuantity,
    required this.unitType,
  });

  // calculate unit price for each dish
  double get perUnitPrice => basePrice / baseQuantity;
}