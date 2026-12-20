import 'package:backup_ipos_hgl/app/backup_app.dart';
import 'package:backup_ipos_hgl/features/token_pln/models/token_pln_receipt.dart';
import 'package:backup_ipos_hgl/features/token_pln/services/token_pln_pdf_service.dart';
import 'package:backup_ipos_hgl/features/token_pln/pages/token_pln_preview_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('token form requires 20 digits and does not create a sale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const BackupIposHglApp());

    await tester.tap(find.text('Cetak PLN'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.enterText(find.byType(TextFormField).first, '20rb');
    await tester.enterText(
      find.byType(TextFormField).last,
      '1234567890123456789',
    );
    await tester.tap(find.text('Cetak'));
    await tester.pumpAndSettle();
    expect(find.text('No. Stroom harus tepat 20 digit.'), findsOneWidget);
    expect(find.byType(TokenPlnPreviewPage), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).last,
      '12345678901234567890',
    );
    await tester.tap(find.text('Cetak'));
    await tester.pumpAndSettle();
    expect(find.byType(TokenPlnPreviewPage), findsOneWidget);
    expect(find.text('20RB'), findsOneWidget);
    expect(find.text('1234 5678 9012 3456 7890'), findsOneWidget);
    expect(
      tester.getSize(find.text('1234 5678 9012 3456 7890')).height,
      greaterThan(50),
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets('thermal PDF can be generated from a token receipt', (
    tester,
  ) async {
    final receipt = TokenPlnReceipt(
      nominal: '50RB',
      stroomNumber: '12345678901234567890',
      printedAt: DateTime(2026, 12, 20, 14, 5),
    );
    expect(receipt.dateLabel, 'Minggu, 20 Desember 2026');
    expect(receipt.timeLabel, '14:05');
    expect(receipt.stroomNumber, '12345678901234567890');
    expect(receipt.formattedStroomNumber, '1234 5678 9012 3456 7890');
    final bytes = await TokenPlnPdfService.generate(receipt);
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
