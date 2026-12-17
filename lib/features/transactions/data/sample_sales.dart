import '../models/cart_item.dart';
import '../models/sale.dart';

List<Sale> sampleSales() {
  final now = DateTime.now();
  return [
    Sale(
      id: 'CONTOH-001',
      createdAt: DateTime(now.year, now.month, now.day, 10, 25),
      customer: 'UMUM',
      customerType: CustomerType.umum,
      items: const [
        CartItem(
          name: 'Kabel Data Type-C',
          code: 'KBL-001',
          unitPrice: 35000,
          quantity: 2,
        ),
        CartItem(name: 'Charger 20W', code: '', unitPrice: 95000, quantity: 1),
      ],
      isSample: true,
    ),
    Sale(
      id: 'CONTOH-002',
      createdAt: now.subtract(const Duration(days: 1)),
      customer: 'Toko Sinar',
      customerType: CustomerType.grosir,
      items: const [
        CartItem(
          name: 'Tempered Glass',
          code: 'TG-01',
          unitPrice: 12000,
          quantity: 10,
        ),
      ],
      isSample: true,
    ),
  ];
}
