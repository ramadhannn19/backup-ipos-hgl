import 'cart_item.dart';

enum CustomerType { umum, grosir }

enum Ipos5Status { pending, done }

enum IposEmployee {
  ramadhan('Ramadhan'),
  aryati('Aryati');

  const IposEmployee(this.label);

  final String label;
}

class Sale {
  const Sale({
    required this.id,
    required this.createdAt,
    required this.customer,
    required this.customerType,
    required this.items,
  });

  final String id;
  final DateTime createdAt;
  final String customer;
  final CustomerType customerType;
  final List<CartItem> items;

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
