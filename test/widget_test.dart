import 'package:backup_ipos_hgl/app/backup_app.dart';
import 'package:backup_ipos_hgl/features/history/widgets/receipt_preview.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home is ready for a new transaction', (tester) async {
    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.text('Backup IPOS HGL'), findsOneWidget);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);
    expect(find.text('Keranjang'), findsOneWidget);
    final customerType = tester.widget<SegmentedButton<CustomerType>>(
      find.byType(SegmentedButton<CustomerType>),
    );
    expect(customerType.selected, {CustomerType.grosir});
    expect(
      tester.getTopLeft(find.text('GROSIR')).dx,
      lessThan(tester.getTopLeft(find.text('UMUM')).dx),
    );
  });

  testWidgets('adds a product and saves a temporary transaction', (
    tester,
  ) async {
    await tester.pumpWidget(const BackupIposHglApp());

    await tester.enterText(find.byType(TextField).first, 'Toko HGL');
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Perdana'), findsOneWidget);
    expect(find.text('LCD'), findsOneWidget);
    expect(find.text('Aksesoris'), findsOneWidget);
    await tester.tap(find.text('Voucher').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), '20000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();

    expect(find.text('Voucher'), findsOneWidget);
    expect(find.text('Rp20.000'), findsWidgets);

    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat transaksi'), findsOneWidget);
    expect(find.text('Toko HGL'), findsOneWidget);
    expect(find.text('Rp20.000'), findsWidgets);

    await tester.tap(find.byType(ReceiptPreview).first);
    await tester.pumpAndSettle();
    final zoomViewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(
      zoomViewer.transformationController!.value.entry(0, 0),
      greaterThan(1),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    final customerType = tester.widget<SegmentedButton<CustomerType>>(
      find.byType(SegmentedButton<CustomerType>),
    );
    expect(customerType.selected, {CustomerType.grosir});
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
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ReceiptPreview).first);
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('places form and cart side by side on a tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Keranjang')).dx,
      greaterThan(tester.getTopLeft(find.text('Tambah produk')).dx),
    );
  });
}
