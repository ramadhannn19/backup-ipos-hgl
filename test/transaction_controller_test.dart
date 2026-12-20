import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:backup_ipos_hgl/features/transactions/controllers/transaction_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('merges only products with matching identity and unit price', () {
    final controller = TransactionController();
    controller.addProduct(name: 'Charger', quantity: 2, unitPrice: 35000);
    controller.addProduct(name: ' charger ', quantity: 1, unitPrice: 35000);
    controller.addProduct(name: 'Charger', quantity: 1, unitPrice: 40000);

    expect(controller.cart.length, 2);
    expect(controller.cart.first.quantity, 3);
    expect(controller.grandTotal, 145000);

    controller.changeQuantity(0, 2);
    expect(controller.grandTotal, 110000);
    controller.removeProduct(1);
    expect(controller.grandTotal, 70000);
  });

  test('saves a sale and resets the cart and customer', () {
    final controller = TransactionController();
    expect(controller.customerType, CustomerType.grosir);
    controller.setCustomerName('Toko HGL');
    controller.addProduct(name: 'Kabel', quantity: 2, unitPrice: 10000);

    final sale = controller.saveSale();

    expect(sale?.customer, 'Toko HGL');
    expect(sale?.total, 20000);
    expect(controller.todaySales.length, 1);
    expect(controller.cart, isEmpty);
    expect(controller.customerType, CustomerType.grosir);
    expect(controller.saveSale(), isNull);
  });

  test('manual items with different categories or codes stay separate', () {
    final controller = TransactionController();
    addTearDown(controller.dispose);
    controller.addProduct(
      name: 'Samsung A12',
      category: 'LCD',
      code: 'A1',
      quantity: 1,
      unitPrice: 20000,
    );
    controller.addProduct(
      name: 'Samsung A12',
      category: 'Baterai',
      code: 'A1',
      quantity: 1,
      unitPrice: 20000,
    );
    controller.addProduct(
      name: 'Samsung A12',
      category: 'LCD',
      code: 'B2',
      quantity: 1,
      unitPrice: 20000,
    );
    controller.addProduct(
      name: 'Samsung A12',
      category: 'LCD',
      code: 'A1',
      quantity: 2,
      unitPrice: 20000,
    );

    expect(controller.cart, hasLength(3));
    expect(controller.cart.first.quantity, 3);
    expect(controller.cart.first.subtotal, 60000);
  });
}
