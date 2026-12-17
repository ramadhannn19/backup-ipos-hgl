class CartItem {
  const CartItem({
    required this.name,
    this.category = '',
    this.code = '',
    required this.unitPrice,
    required this.quantity,
  });

  final String name;
  final String category;
  final String code;
  final int unitPrice;
  final int quantity;

  int get subtotal => unitPrice * quantity;

  String get identity =>
      '${category.trim().toLowerCase()}|${name.trim().toLowerCase()}|${code.trim().toLowerCase()}|$unitPrice';

  CartItem withQuantity(int value) => CartItem(
    name: name,
    category: category,
    code: code,
    unitPrice: unitPrice,
    quantity: value,
  );
}
