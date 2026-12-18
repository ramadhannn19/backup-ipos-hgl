import 'dart:convert';

import 'package:backup_ipos_hgl/features/history/services/receipt_pdf_service.dart';
import 'package:backup_ipos_hgl/features/transactions/models/cart_item.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sale = Sale(
    id: 'TRX-101',
    createdAt: DateTime(2026, 12, 18, 10, 25),
    customer: 'IYAS Cél',
    customerType: CustomerType.grosir,
    items: const [
      CartItem(
        name: 'Voucher Telkomsel 7 GB - 1 H',
        unitPrice: 15000,
        quantity: 2,
      ),
      CartItem(
        name: 'LCD Samsung A12',
        category: 'LCD',
        code: 'LCD-A12',
        unitPrice: 200000,
        quantity: 1,
      ),
    ],
  );

  test('generates a readable 58 mm PDF with embedded Unicode font', () async {
    final bytes = await ReceiptPdfService.generate(sale);
    final pdf = latin1.decode(bytes);

    expect(pdf.startsWith('%PDF-'), isTrue);
    expect(pdf.trimRight().endsWith('%%EOF'), isTrue);
    final mediaBox = RegExp(
      r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
    ).firstMatch(pdf);
    expect(mediaBox, isNotNull);
    expect(double.parse(mediaBox!.group(1)!), closeTo(58 * 72 / 25.4, 0.2));
    expect(double.parse(mediaBox.group(2)!), greaterThan(100));
    expect(pdf.contains('/FontFile2'), isTrue);
    expect(pdf.contains('/ToUnicode'), isTrue);
    expect(pdf.contains('Nota TRX-101'), isTrue);
  });

  test('DONE receipt includes additional status content', () async {
    final pending = latin1.decode(await ReceiptPdfService.generate(sale));
    final done = latin1.decode(
      await ReceiptPdfService.generate(sale, confirmedBy: IposEmployee.aryati),
    );
    final pageHeight = RegExp(
      r'/MediaBox\s*\[\s*0\s+0\s+[\d.]+\s+([\d.]+)\s*\]',
    );

    final pendingHeight = double.parse(
      pageHeight.firstMatch(pending)!.group(1)!,
    );
    final doneHeight = double.parse(pageHeight.firstMatch(done)!.group(1)!);
    expect(doneHeight, greaterThan(pendingHeight));
  });
}
