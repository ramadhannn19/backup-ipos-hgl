import 'dart:async';

import 'package:flutter/foundation.dart';

import 'printer_config.dart';
import 'printer_service.dart';
import 'printer_status.dart';

class PrinterManager extends ChangeNotifier {
  PrinterManager({PrinterService? service})
    : _service = service ?? BluetoothPrinterService() {
    _subscription = _service.connectionChanges.listen(_onConnectionChanged);
  }

  final PrinterService _service;
  late final StreamSubscription<PrinterConnectionEvent> _subscription;
  PrinterStatus _status = PrinterStatus.disconnected;
  PrinterDevice? _device;
  List<PrinterDevice> _pairedDevices = const [];

  PrinterStatus get status => _status;
  PrinterDevice? get device => _device;
  List<PrinterDevice> get pairedDevices => _pairedDevices;

  void _onConnectionChanged(PrinterConnectionEvent event) {
    _status = event.connected
        ? PrinterStatus.connected
        : PrinterStatus.disconnected;
    notifyListeners();
  }

  Future<void> refreshDevices() async {
    _pairedDevices = await _service.listPairedDevices();
    notifyListeners();
  }

  Future<void> connect(PrinterDevice device) async {
    _device = device;
    _status = PrinterStatus.connecting;
    notifyListeners();
    try {
      await _service.connect(device.address);
      _status = PrinterStatus.connected;
    } catch (_) {
      _status = PrinterStatus.disconnected;
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> reconnect() async {
    final device = _device;
    if (device == null) {
      throw const PrinterException(
        'Pilih printer di Pengaturan terlebih dahulu.',
      );
    }
    await connect(device);
  }

  Future<void> disconnect() async {
    await _service.disconnect();
    _status = PrinterStatus.disconnected;
    notifyListeners();
  }

  Future<void> ensureConnected() async {
    if (_status != PrinterStatus.connected || !await _service.isConnected()) {
      _status = PrinterStatus.disconnected;
      notifyListeners();
      throw const PrinterException(
        'Printer belum terhubung. Hubungkan di Pengaturan.',
      );
    }
  }

  Future<void> print(Uint8List bytes) async {
    await ensureConnected();
    try {
      await _service.write(bytes);
    } catch (_) {
      _status = PrinterStatus.disconnected;
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _service.dispose();
    super.dispose();
  }
}
