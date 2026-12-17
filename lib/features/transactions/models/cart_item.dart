class CartItem {
  const CartItem({
    required this.name,
    required this.code,
    required this.unitPrice,
    required this.quantity,
  });

  final String name;
  final String code;
  final int unitPrice;
  final int quantity;

  int get subtotal => unitPrice * quantity;

  String get identity =>
      '${name.trim().toLowerCase()}|${code.trim().toLowerCase()}|$unitPrice';

  CartItem withQuantity(int value) =>
      CartItem(name: name, code: code, unitPrice: unitPrice, quantity: value);
}
