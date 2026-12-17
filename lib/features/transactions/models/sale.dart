import 'cart_item.dart';

enum CustomerType { umum, grosir }

class Sale {
  const Sale({
    required this.id,
    required this.createdAt,
    required this.customer,
    required this.customerType,
    required this.items,
    this.isSample = false,
  });

  final String id;
  final DateTime createdAt;
  final String customer;
  final CustomerType customerType;
  final List<CartItem> items;
  final bool isSample;

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
