import 'package:backup_ipos_hgl/features/history/history_page.dart';
import 'package:backup_ipos_hgl/features/history/widgets/receipt_paper.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:backup_ipos_hgl/features/transactions/transaction_controller.dart';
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
