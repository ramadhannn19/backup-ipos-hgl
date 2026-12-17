import 'package:backup_ipos_hgl/app/backup_app.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard opens the transaction form', (tester) async {
    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.text('Backup IPOS HGL'), findsOneWidget);
    expect(find.text('OFFLINE'), findsOneWidget);

    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Transaksi baru'), findsOneWidget);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);
  });

  testWidgets('adds a product and saves a temporary transaction', (
    tester,
  ) async {
    await tester.pumpWidget(const BackupIposHglApp());
    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GROSIR'));
    await tester.enterText(find.byType(TextField).first, 'Toko HGL');
    await tester.enterText(find.byType(TextFormField).at(0), 'Kabel Data');
    await tester.enterText(find.byType(TextFormField).at(3), '20000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();

    expect(find.text('Kabel Data'), findsOneWidget);
    expect(find.text('Rp20.000'), findsWidgets);

    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat transaksi'), findsOneWidget);
    expect(find.text('Toko HGL'), findsOneWidget);
    expect(find.text('Rp20.000'), findsOneWidget);

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    final customerType = tester.widget<SegmentedButton<CustomerType>>(
      find.byType(SegmentedButton<CustomerType>),
    );
    expect(customerType.selected, {CustomerType.umum});
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );
  });

  testWidgets('uses phone navigation on a narrow display', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Transaksi baru'), findsOneWidget);
  });

  testWidgets('places form and cart side by side on a tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Keranjang')).dx,
      greaterThan(tester.getTopLeft(find.text('Tambah produk')).dx),
    );
  });
}
