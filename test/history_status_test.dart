import 'package:backup_ipos_hgl/features/history/pages/history_page.dart';
import 'package:backup_ipos_hgl/features/history/widgets/receipt_paper.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:backup_ipos_hgl/features/transactions/controllers/transaction_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'IPOS5 confirmation stays with the transaction ID and cannot change',
    () {
      final controller = TransactionController();
      addTearDown(controller.dispose);
      controller.addProduct(name: 'Voucher', quantity: 1, unitPrice: 10000);
      final first = controller.saveSale()!;
      controller.addProduct(name: 'Perdana', quantity: 1, unitPrice: 20000);
      final second = controller.saveSale()!;

      expect(first.id, isNot(second.id));
      expect(controller.iposStatusFor(first.id), Ipos5Status.pending);
      expect(controller.iposStatusFor(second.id), Ipos5Status.pending);
      expect(controller.confirmIpos5(first.id, IposEmployee.ramadhan), isTrue);
      expect(controller.iposStatusFor(first.id), Ipos5Status.done);
      expect(controller.iposConfirmedBy(first.id), IposEmployee.ramadhan);
      expect(controller.iposStatusFor(second.id), Ipos5Status.pending);
      expect(controller.confirmIpos5(first.id, IposEmployee.aryati), isFalse);
      expect(controller.iposConfirmedBy(first.id), IposEmployee.ramadhan);
      expect(controller.confirmIpos5('UNKNOWN', IposEmployee.aryati), isFalse);
      expect(controller.iposStatusFor('UNKNOWN'), Ipos5Status.pending);
    },
  );

  test('only pending sales can be deleted by transaction ID', () {
    final controller = TransactionController();
    addTearDown(controller.dispose);
    controller.addProduct(name: 'Voucher', quantity: 1, unitPrice: 10000);
    final pending = controller.saveSale()!;
    controller.addProduct(name: 'Perdana', quantity: 1, unitPrice: 20000);
    final done = controller.saveSale()!;
    expect(controller.confirmIpos5(done.id, IposEmployee.ramadhan), isTrue);

    expect(controller.deleteSale(done.id), isFalse);
    expect(controller.deleteSale('UNKNOWN'), isFalse);
    expect(controller.deleteSale(pending.id), isTrue);
    expect(controller.sales.map((sale) => sale.id), [done.id]);
    expect(controller.iposConfirmedBy(done.id), IposEmployee.ramadhan);
    expect(controller.deleteSale(pending.id), isFalse);
  });

  testWidgets('history confirms deletion and updates immediately', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TransactionController();
    addTearDown(controller.dispose);
    controller.addProduct(name: 'Voucher', quantity: 1, unitPrice: 10000);
    final sale = controller.saveSale()!;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => HistoryPage(controller: controller),
          ),
        ),
      ),
    );

    final deleteButton = find.byTooltip('Hapus nota');
    expect(deleteButton, findsOneWidget);
    await tester.ensureVisible(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Hapus nota?'), findsOneWidget);
    expect(controller.sales.single.id, sale.id);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(controller.sales.single.id, sale.id);

    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(controller.sales, isEmpty);
    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets(
    'history requires an employee and keeps DONE visible when zoomed',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = TransactionController();
      addTearDown(controller.dispose);
      controller.addProduct(name: 'Voucher', quantity: 1, unitPrice: 10000);
      final sale = controller.saveSale()!;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedBuilder(
              animation: controller,
              builder: (context, _) => HistoryPage(controller: controller),
            ),
          ),
        ),
      );

      expect(find.text('BELUM DIINPUT KE IPOS5'), findsOneWidget);
      expect(find.text('Konfirmasi'), findsOneWidget);
      await tester.ensureVisible(find.byType(ReceiptPaper).first);
      await tester.tap(find.byType(ReceiptPaper).first);
      await tester.pumpAndSettle();
      expect(find.text('SHARE PDF'), findsOneWidget);
      expect(find.text('DONE!'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Konfirmasi'));
      await tester.tap(find.text('Konfirmasi'));
      await tester.pumpAndSettle();

      final confirmButton = find.widgetWithText(
        FilledButton,
        'Konfirmasi DONE',
      );
      expect(tester.widget<FilledButton>(confirmButton).onPressed, isNull);
      expect(find.text('Aryati'), findsOneWidget);
      await tester.tap(find.text('Ramadhan'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirmButton).onPressed, isNotNull);

      await tester.tap(confirmButton);
      await tester.pumpAndSettle();
      expect(controller.iposStatusFor(sale.id), Ipos5Status.done);
      expect(controller.iposConfirmedBy(sale.id), IposEmployee.ramadhan);
      expect(find.text('DONE · Ramadhan'), findsOneWidget);
      expect(find.text('DONE!'), findsOneWidget);
      expect(find.text('Konfirmasi'), findsNothing);
      expect(find.byTooltip('Hapus nota'), findsNothing);

      await tester.ensureVisible(find.byType(ReceiptPaper).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ReceiptPaper).first);
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('DONE!'), findsOneWidget);
      expect(find.text('SHARE PDF'), findsOneWidget);
      expect(
        find.text('Sudah diinput ulang ke IPOS5\noleh Ramadhan.'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(controller.iposConfirmedBy(sale.id), IposEmployee.ramadhan);
    },
  );
}
