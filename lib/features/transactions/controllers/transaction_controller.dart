import 'package:flutter/foundation.dart';

import '../data/transaction_repository.dart';
import '../models/cart_item.dart';
import '../models/sale.dart';

class TransactionController extends ChangeNotifier {
  TransactionRepository? _repository;
  final List<CartItem> _cart = [];
  final List<Sale> _sales = [];
  final Map<String, IposEmployee> _confirmedByTransactionId = {};
  int _lastSaleId = 0;
  CustomerType _customerType = CustomerType.grosir;
  String _customerName = '';

  TransactionRepository? get repository => _repository;

  void loadFrom(TransactionRepository repository) {
    _repository = repository;
    _sales.addAll(repository.loadSales());
    _confirmedByTransactionId.addAll(repository.loadConfirmations());
    _cart.addAll(repository.loadDraftItems());
    final (type, name) = repository.loadDraftCustomer();
    _customerType = type;
    _customerName = name;
    for (final sale in _sales) {
      final value = int.tryParse(sale.id.replaceFirst('TRX-', '')) ?? 0;
      if (value > _lastSaleId) _lastSaleId = value;
    }
    notifyListeners();
  }

  void _saveDraft() =>
      _repository?.saveDraft(_cart, _customerType, _customerName);

  List<CartItem> get cart => List.unmodifiable(_cart);
  List<Sale> get sales => List.unmodifiable(_sales);
  Ipos5Status iposStatusFor(String saleId) =>
      _confirmedByTransactionId.containsKey(saleId)
      ? Ipos5Status.done
      : Ipos5Status.pending;
  IposEmployee? iposConfirmedBy(String saleId) =>
      _confirmedByTransactionId[saleId];
  CustomerType get customerType => _customerType;
  String get customerName => _customerName;
  String get customerLabel => _customerName.trim().isEmpty
      ? _customerType.name.toUpperCase()
      : _customerName.trim();
  int get grandTotal => _cart.fold(0, (sum, item) => sum + item.subtotal);
  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);

  bool confirmIpos5(String saleId, IposEmployee employee) {
    if (_confirmedByTransactionId.containsKey(saleId) ||
        !_sales.any((sale) => sale.id == saleId)) {
      return false;
    }
    if (_repository != null && !_repository!.confirmIpos5(saleId, employee)) {
      return false;
    }
    _confirmedByTransactionId[saleId] = employee;
    notifyListeners();
    return true;
  }

  bool deleteSale(String saleId) {
    if (_confirmedByTransactionId.containsKey(saleId)) return false;
    final index = _sales.indexWhere((sale) => sale.id == saleId);
    if (index == -1) return false;
    if (_repository != null && !_repository!.deleteSale(saleId)) return false;
    _sales.removeAt(index);
    notifyListeners();
    return true;
  }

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
    _repository?.saveDraftCustomer(_customerType, _customerName);
    notifyListeners();
  }

  void setCustomerName(String value) {
    _customerName = value;
    _repository?.saveDraftCustomer(_customerType, _customerName);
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
    _saveDraft();
    notifyListeners();
  }

  void changeQuantity(int index, int quantity) {
    if (index < 0 || index >= _cart.length) return;
    if (quantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].withQuantity(quantity);
    }
    _saveDraft();
    notifyListeners();
  }

  void removeProduct(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart.removeAt(index);
    _saveDraft();
    notifyListeners();
  }

  void editProduct(int index, {required String name, required int unitPrice}) {
    if (index < 0 || index >= _cart.length) return;
    final current = _cart[index];
    final edited = CartItem(
      name: name.trim(),
      category: current.category,
      code: current.code,
      unitPrice: unitPrice,
      quantity: current.quantity,
    );
    final matchingIndex = _cart.indexWhere(
      (item) => item.identity == edited.identity,
    );
    if (matchingIndex >= 0 && matchingIndex != index) {
      _cart[matchingIndex] = _cart[matchingIndex].withQuantity(
        _cart[matchingIndex].quantity + edited.quantity,
      );
      _cart.removeAt(index);
    } else {
      _cart[index] = edited;
    }
    _saveDraft();
    notifyListeners();
  }

  Sale? saveSale() {
    if (_cart.isEmpty) return null;
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch;
    _lastSaleId = timestamp > _lastSaleId ? timestamp : _lastSaleId + 1;
    final sale = Sale(
      id: 'TRX-$_lastSaleId',
      createdAt: now,
      customer: customerLabel,
      customerType: _customerType,
      items: List.unmodifiable(_cart),
    );
    _repository?.saveSale(sale);
    _sales.insert(0, sale);
    _cart.clear();
    _customerType = CustomerType.grosir;
    _customerName = '';
    notifyListeners();
    return sale;
  }
}
