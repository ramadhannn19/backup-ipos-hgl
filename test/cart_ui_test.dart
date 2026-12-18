import 'package:backup_ipos_hgl/core/theme/app_theme.dart';
import 'package:backup_ipos_hgl/features/transactions/transaction_controller.dart';
import 'package:backup_ipos_hgl/features/transactions/widgets/keranjang/cart_item_row.dart';
import 'package:backup_ipos_hgl/features/transactions/widgets/keranjang/cart_panel.dart';
import 'package:backup_ipos_hgl/features/transactions/widgets/keranjang/transaction_total_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _cartHarness(TransactionController controller, {bool wide = false}) =>
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CartPanel(controller: controller),
                const SizedBox(height: 10),
                TransactionTotalBar(
                  controller: controller,
                  wide: wide,
                  onSave: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('compact cart places total below items and supports actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = TransactionController();
    addTearDown(controller.dispose);
    for (var i = 1; i <= 12; i++) {
      controller.addProduct(
        name: 'Produk $i',
        category: 'LCD',
        code: 'K$i',
        quantity: 1,
        unitPrice: i * 10000,
      );
    }
    await tester.pumpWidget(_cartHarness(controller));
    expect(find.byType(CartItemRow), findsNWidgets(12));
    expect(
      tester.getSize(find.byType(CartItemRow).first).height,
      lessThan(120),
    );
    expect(find.text('LCD • K1'), findsOneWidget);
    final footerY = tester.getTopLeft(find.byType(TransactionTotalBar)).dy;
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(TransactionTotalBar)).dy,
      lessThan(footerY),
    );

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah jumlah').first);
    await tester.pumpAndSettle();
    expect(controller.cart.first.quantity, 2);
    expect(find.text('Rp790.000'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit produk').first);
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), 'Produk revisi');
    await tester.enterText(fields.at(1), '15000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(controller.cart.first.name, 'Produk revisi');
    expect(controller.cart.first.quantity, 2);
    expect(controller.cart.first.unitPrice, 15000);
    expect(controller.cart.first.code, 'K1');

    await tester.ensureVisible(find.byTooltip('Hapus produk').first);
    await tester.tap(find.byTooltip('Hapus produk').first);
    await tester.pumpAndSettle();
    expect(controller.cart, hasLength(11));
  });

  testWidgets('editing a row keeps existing merge behavior', (tester) async {
    final controller = TransactionController();
    addTearDown(controller.dispose);
    controller.addProduct(
      name: 'LCD A',
      category: 'LCD',
      code: 'A1',
      quantity: 2,
      unitPrice: 20000,
    );
    controller.addProduct(
      name: 'LCD B',
      category: 'LCD',
      code: 'A1',
      quantity: 1,
      unitPrice: 20000,
    );
    await tester.pumpWidget(_cartHarness(controller));
    await tester.tap(find.byTooltip('Edit produk').last);
    await tester.pumpAndSettle();
    final nameField = find
        .descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextFormField),
        )
        .first;
    await tester.enterText(nameField, ' ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Keterangan wajib diisi'), findsOneWidget);
    expect(controller.cart, hasLength(2));

    await tester.enterText(nameField, 'LCD A');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(controller.cart, hasLength(1));
    expect(controller.cart.single.quantity, 3);
    expect(controller.grandTotal, 60000);
  });

  testWidgets('cart rows fit a tablet without overflow', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = TransactionController();
    addTearDown(controller.dispose);
    controller.addProduct(
      name: 'LCD Samsung A12',
      category: 'LCD',
      code: 'K-001',
      quantity: 5,
      unitPrice: 125000,
    );
    await tester.pumpWidget(_cartHarness(controller, wide: true));
    expect(tester.takeException(), isNull);
    expect(find.text('Rp625.000'), findsWidgets);
  });
}
