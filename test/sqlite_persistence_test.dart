import 'dart:io';

import 'package:backup_ipos_hgl/features/transactions/controllers/transaction_controller.dart';
import 'package:backup_ipos_hgl/features/transactions/data/product_template_store.dart';
import 'package:backup_ipos_hgl/features/transactions/data/transaction_repository.dart';
import 'package:backup_ipos_hgl/features/transactions/models/product_template.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sales, IPOS status, templates, and draft survive reopening SQLite', () {
    final directory = Directory.systemTemp.createTempSync('ipos_sqlite_test_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}${Platform.pathSeparator}data.db';

    final firstDb = TransactionRepository.openAt(path);
    final first = TransactionController()..loadFrom(firstDb);
    first.setCustomerName('Toko HGL');
    first.addProduct(name: 'Kabel', quantity: 2, unitPrice: 10000);
    final sale = first.saveSale()!;
    expect(first.confirmIpos5(sale.id, IposEmployee.ramadhan), isTrue);
    first.addProduct(name: 'Charger', quantity: 1, unitPrice: 30000);
    first.setCustomerType(CustomerType.umum);
    final templates = ProductTemplateStore(repository: firstDb);
    templates.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Telkomsel',
      quota: '10 GB',
      validity: '7 H',
    );
    templates.toggleFavorite(
      templates
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .single,
    );
    templates.dispose();
    first.dispose();
    firstDb.close();

    final secondDb = TransactionRepository.openAt(path);
    final second = TransactionController()..loadFrom(secondDb);
    expect(second.sales.single.id, sale.id);
    expect(second.sales.single.total, 20000);
    expect(second.sales.single.items.single.quantity, 2);
    expect(second.iposConfirmedBy(sale.id), IposEmployee.ramadhan);
    expect(second.deleteSale(sale.id), isFalse);
    expect(second.cart.single.name, 'Charger');
    expect(second.customerType, CustomerType.umum);
    final loadedTemplates = ProductTemplateStore(repository: secondDb);
    expect(
      loadedTemplates
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .single
          .isFavorite,
      isTrue,
    );
    loadedTemplates.dispose();
    second.dispose();
    secondDb.close();
  });
}
