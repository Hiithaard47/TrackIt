import 'menu_item.dart';

enum OrderStatus { pending, completed, cancelled }

class OrderItem {
  final MenuItem menuItem;
  final int quantity;

  OrderItem({required this.menuItem, required this.quantity});

  double get itemTotal => menuItem.price * quantity;
}

class Order {
  final String id;
  final String customerName;
  final DateTime pickupTime;
  final List items;
  OrderStatus status;

  Order({
    required this.id,
    required this.customerName,
    required this.pickupTime,
    required this.items,
    this.status = OrderStatus.pending,
  });

  // Automatically calculates the total price
  double get totalAmount {
    return items.fold(0, (sum, item) => sum + item.itemTotal);
  }

  // Generates the WhatsApp-ready text block
  String generateWhatsAppBill() {
    StringBuffer bill = StringBuffer();
    bill.writeln("🧾 *Order Details*");
    bill.writeln("Customer: $customerName");
    // We will format this date nicely later
    bill.writeln("Pickup: ${pickupTime.hour}:${pickupTime.minute}");
    bill.writeln("-------------------");

    for (var item in items) {
      bill.writeln("${item.menuItem.name} x${item.quantity} - AED${item.itemTotal}");
    }

    bill.writeln("-------------------");
    bill.writeln("*Total: AED$totalAmount*");
    return bill.toString();
  }
}