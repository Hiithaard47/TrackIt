import 'package:hive/hive.dart';
import 'menu_item.dart';

part 'order.g.dart';

@HiveType(typeId: 1)
enum OrderStatus {
  @HiveField(0) pending,
  @HiveField(1) completed,
  @HiveField(2) cancelled
}

@HiveType(typeId: 2)
class OrderItem extends HiveObject {
  @HiveField(0)
  final MenuItem menuItem;

  @HiveField(1)
  final int quantity;

  OrderItem({required this.menuItem, required this.quantity});

  // Multiplies the exact per-unit cost by however many pcs/gms the customer ordered
  double get itemTotal => menuItem.perUnitPrice * quantity;
}

@HiveType(typeId: 3)
class Order extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String customerName;

  @HiveField(2)
  final DateTime pickupTime;

  @HiveField(3)
  final List<OrderItem> items;

  @HiveField(4)
  OrderStatus status;

  Order({
    required this.id,
    required this.customerName,
    required this.pickupTime,
    required this.items,
    this.status = OrderStatus.pending,
  });

  double get totalAmount {
    return items.fold(0, (sum, item) => sum + item.itemTotal);
  }

  String generateWhatsAppBill() {
    StringBuffer bill = StringBuffer();
    bill.writeln("🧾 *Order Details*");
    bill.writeln("Customer: $customerName");
    bill.writeln("Pickup: ${pickupTime.hour}:${pickupTime.minute.toString().padLeft(2, '0')}");
    bill.writeln("-------------------");

    for (var item in items) {
      // Now it formats like: Aloo Paratha x5 pcs - 20.00 AED
      bill.writeln("${item.menuItem.name} x ${item.quantity} ${item.menuItem.unitType} - ${item.itemTotal.toStringAsFixed(2)} AED");
    }

    bill.writeln("-------------------");
    bill.writeln("*Total: ${totalAmount.toStringAsFixed(2)} AED*");
    return bill.toString();
  }
}