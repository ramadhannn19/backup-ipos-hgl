import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:backup_ipos_hgl/core/printer/printer_config.dart';
import 'package:backup_ipos_hgl/core/printer/printer_manager.dart';
import 'package:backup_ipos_hgl/core/printer/printer_service.dart';
import 'package:backup_ipos_hgl/core/printer/printer_status.dart';
import 'package:backup_ipos_hgl/features/history/widgets/receipt_viewer.dart';
import 'package:backup_ipos_hgl/features/token_pln/models/token_pln_receipt.dart';
import 'package:backup_ipos_hgl/features/token_pln/pages/token_pln_preview_page.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:backup_ipos_hgl/features/transactions/controllers/transaction_controller.dart';
import 'package:backup_ipos_hgl/features/transactions/pages/transaction_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _device = PrinterDevice(
  name: 'Thermal 58mm',
  address: '00:11:22:33:44:55',
);

class _FakePrinterService implements PrinterService {
  final _changes = StreamController<PrinterConnectionEvent>.broadcast();
  final writes = <Uint8List>[];
  bool connected = false;
  bool failNextWrite = false;
  int connectionCount = 0;

  @override
  Stream<PrinterConnectionEvent> get connectionChanges => _changes.stream;

  @override
  Future<List<PrinterDevice>> listPairedDevices() async => [_device];

  @override
  Future<void> connect(String address) async {
    connectionCount++;
    connected = true;
    _changes.add(PrinterConnectionEvent(connected: true, address: address));
  }

  @override
  Future<void> disconnect() async => simulateDisconnect();

  void simulateDisconnect() {
    connected = false;
    _changes.add(const PrinterConnectionEvent(connected: false));
  }

  @override
  Future<bool> isConnected() async => connected;

  @override
  Future<void> write(Uint8List bytes) async {
    if (!connected) throw const PrinterException('Printer terputus.');
    if (failNextWrite) {
      failNextWrite = false;
      throw const PrinterException('Kertas habis.');
    }
    writes.add(bytes);
  }

  @override
  void dispose() => _changes.close();
}

void main() {
  test(
    'printer status handles disconnect, blocked print, and reconnect',
    () async {
      final service = _FakePrinterService();
      final manager = PrinterManager(service: service);
      addTearDown(manager.dispose);

      await manager.connect(_device);
      expect(manager.status, PrinterStatus.connected);
      service.simulateDisconnect();
      await Future<void>.delayed(Duration.zero);
      expect(manager.status, PrinterStatus.disconnected);
      await expectLater(
        manager.print(Uint8List.fromList([1, 2])),
        throwsA(isA<PrinterException>()),
      );
      expect(service.writes, isEmpty);

      await manager.reconnect();
      await manager.print(Uint8List.fromList([1, 2]));
      expect(manager.status, PrinterStatus.connected);
      expect(service.connectionCount, 2);
      expect(service.writes, hasLength(1));
    },
  );

  testWidgets('Token PLN prints actual preview data through shared manager', (
    tester,
  ) async {
    final service = _FakePrinterService();
    final manager = PrinterManager(service: service);
    addTearDown(manager.dispose);
    await manager.connect(_device);
    final receipt = TokenPlnReceipt(
      nominal: '50RB',
      stroomNumber: '12345678901234567890',
      printedAt: DateTime(2026, 12, 20, 14, 5),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: TokenPlnPreviewPage(receipt: receipt, printerManager: manager),
      ),
    );

    await tester.tap(find.text('Cetak BT'));
    await tester.pumpAndSettle();
    final printed = latin1.decode(service.writes.single);
    expect(printed, contains('HAURGEULIS CELL'));
    expect(printed, contains('50RB'));
    expect(printed, contains('1234 5678 9012 3456 7890'));

    service.simulateDisconnect();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cetak BT'));
    await tester.pumpAndSettle();
    expect(service.writes, hasLength(1));
    expect(find.textContaining('Printer belum terhubung'), findsWidgets);

    await manager.reconnect();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cetak BT'));
    await tester.pumpAndSettle();
    expect(service.writes, hasLength(2));
  });

  testWidgets('transaction prints the saved sale exactly once', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakePrinterService();
    final manager = PrinterManager(service: service);
    final controller = TransactionController();
    addTearDown(manager.dispose);
    addTearDown(controller.dispose);
    await manager.connect(_device);
    controller.setCustomerName('IYAS Cell');
    controller.addProduct(
      name: 'LCD Samsung A12',
      category: 'LCD',
      quantity: 2,
      unitPrice: 50000,
    );
    var savedCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionPage(
            controller: controller,
            printerManager: manager,
            onSaved: () => savedCount++,
          ),
        ),
      ),
    );

    final printButton = find.byTooltip('Simpan & Cetak Bluetooth');
    await tester.ensureVisible(printButton);
    await tester.pumpAndSettle();
    await tester.tap(printButton);
    await tester.pumpAndSettle();

    expect(controller.sales, hasLength(1));
    expect(controller.cart, isEmpty);
    expect(savedCount, 1);
    expect(service.writes, hasLength(1));
    final printed = latin1.decode(service.writes.single);
    expect(printed, contains(controller.sales.single.id));
    expect(printed, contains('IYAS Cell'));
    expect(printed, contains('LCD Samsung A12'));
    expect(printed, contains('2 x Rp50.000'));
    expect(printed, contains('Rp100.000'));
  });

  testWidgets('disconnected printer does not save a transaction', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakePrinterService();
    final manager = PrinterManager(service: service);
    final controller = TransactionController();
    addTearDown(manager.dispose);
    addTearDown(controller.dispose);
    controller.addProduct(name: 'Voucher 7 GB', quantity: 1, unitPrice: 10000);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionPage(
            controller: controller,
            printerManager: manager,
            onSaved: () {},
          ),
        ),
      ),
    );

    final printButton = find.byTooltip('Simpan & Cetak Bluetooth');
    await tester.ensureVisible(printButton);
    await tester.pumpAndSettle();
    await tester.tap(printButton);
    await tester.pump();
    expect(controller.sales, isEmpty);
    expect(controller.cart, hasLength(1));
    expect(service.writes, isEmpty);
    expect(find.textContaining('Printer belum terhubung'), findsWidgets);
  });

  testWidgets('print failure keeps one saved sale without duplicating it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakePrinterService()..failNextWrite = true;
    final manager = PrinterManager(service: service);
    final controller = TransactionController();
    addTearDown(manager.dispose);
    addTearDown(controller.dispose);
    await manager.connect(_device);
    controller.addProduct(name: 'LCD A12', quantity: 1, unitPrice: 75000);
    var savedCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionPage(
            controller: controller,
            printerManager: manager,
            onSaved: () => savedCount++,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Simpan & Cetak Bluetooth'));
    await tester.pumpAndSettle();
    expect(controller.sales, hasLength(1));
    expect(controller.cart, isEmpty);
    expect(savedCount, 1);
    expect(service.writes, isEmpty);
    expect(
      find.textContaining('Transaksi tersimpan, tetapi cetak gagal'),
      findsOneWidget,
    );
  });

  testWidgets('History reprints a DONE sale without saving another sale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakePrinterService();
    final manager = PrinterManager(service: service);
    final controller = TransactionController();
    addTearDown(manager.dispose);
    addTearDown(controller.dispose);
    await manager.connect(_device);
    controller.addProduct(name: 'Voucher 7 GB', quantity: 2, unitPrice: 15000);
    final sale = controller.saveSale()!;
    controller.confirmIpos5(sale.id, IposEmployee.ramadhan);

    await tester.pumpWidget(
      MaterialApp(
        home: ReceiptViewer(
          sale: sale,
          confirmedBy: controller.iposConfirmedBy(sale.id),
          printerManager: manager,
        ),
      ),
    );
    await tester.tap(find.text('Cetak Ulang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cetak Ulang'));
    await tester.pumpAndSettle();

    expect(service.writes, hasLength(2));
    for (final bytes in service.writes) {
      final printed = latin1.decode(bytes);
      expect(printed, contains(sale.id));
      expect(printed, contains('Voucher 7 GB'));
      expect(printed, contains('Rp30.000'));
      expect(printed, contains('DONE!'));
      expect(printed, contains('Ramadhan'));
    }
    expect(controller.sales, hasLength(1));
    expect(controller.iposConfirmedBy(sale.id), IposEmployee.ramadhan);
  });

  testWidgets('History reprint shows a clear message while disconnected', (
    tester,
  ) async {
    final service = _FakePrinterService();
    final manager = PrinterManager(service: service);
    final controller = TransactionController();
    addTearDown(manager.dispose);
    addTearDown(controller.dispose);
    controller.addProduct(name: 'LCD TEST', quantity: 1, unitPrice: 20000);
    final sale = controller.saveSale()!;
    await tester.pumpWidget(
      MaterialApp(
        home: ReceiptViewer(sale: sale, printerManager: manager),
      ),
    );

    await tester.tap(find.text('Cetak Ulang'));
    await tester.pump();
    expect(service.writes, isEmpty);
    expect(controller.sales, hasLength(1));
    expect(find.textContaining('Printer belum terhubung'), findsWidgets);
  });
}
