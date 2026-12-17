import 'package:flutter/foundation.dart';

import 'models/cart_item.dart';
import 'models/sale.dart';

class TransactionController extends ChangeNotifier {
  final List<CartItem> _cart = [];
  final List<Sale> _sales = [];
  CustomerType _customerType = CustomerType.grosir;
  String _customerName = '';

  List<CartItem> get cart => List.unmodifiable(_cart);
  List<Sale> get sales => List.unmodifiable(_sales);
  CustomerType get customerType => _customerType;
  String get customerName => _customerName;
  String get customerLabel => _customerName.trim().isEmpty
      ? _customerType.name.toUpperCase()
      : _customerName.trim();
  int get grandTotal => _cart.fold(0, (sum, item) => sum + item.subtotal);
  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);

  List<Sale> get todaySales {
    final now = DateTime.now();
    return _sales.where((sale) {
      final date = sale.createdAt;
      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList();
  }

  int get todayTotal => todaySales.fold(0, (sum, sale) => sum + sale.total);

  void setCustomerType(CustomerType value) {
    _customerType = value;
    notifyListeners();
  }

  void setCustomerName(String value) {
    _customerName = value;
    notifyListeners();
  }

  void addProduct({
    required String name,
    String category = '',
    String code = '',
    required int quantity,
    required int unitPrice,
  }) {
    final item = CartItem(
      name: name.trim(),
      category: category.trim(),
      code: code.trim(),
      unitPrice: unitPrice,
      quantity: quantity,
    );
    final index = _cart.indexWhere(
      (existing) => existing.identity == item.identity,
    );
    if (index >= 0) {
      _cart[index] = _cart[index].withQuantity(
        _cart[index].quantity + quantity,
      );
    } else {
      _cart.add(item);
    }
    notifyListeners();
  }

  void changeQuantity(int index, int quantity) {
    if (index < 0 || index >= _cart.length) return;
    if (quantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].withQuantity(quantity);
    }
    notifyListeners();
  }

  void removeProduct(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart.removeAt(index);
    notifyListeners();
  }

  Sale? saveSale() {
    if (_cart.isEmpty) return null;
    final now = DateTime.now();
    final sale = Sale(
      id: 'TRX-${now.millisecondsSinceEpoch}',
      createdAt: now,
      customer: customerLabel,
      customerType: _customerType,
      items: List.unmodifiable(_cart),
    );
    _sales.insert(0, sale);
    _cart.clear();
    _customerType = CustomerType.grosir;
    _customerName = '';
    notifyListeners();
    return sale;
  }
}
