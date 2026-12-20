import 'dart:async';

import 'package:flutter/services.dart';

import 'printer_config.dart';
import 'printer_status.dart';

class PrinterException implements Exception {
  const PrinterException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class PrinterService {
  Stream<PrinterConnectionEvent> get connectionChanges;

  Future<List<PrinterDevice>> listPairedDevices();
  Future<void> connect(String address);
  Future<void> disconnect();
  Future<bool> isConnected();
  Future<void> write(Uint8List bytes);
  void dispose();
}

class BluetoothPrinterService implements PrinterService {
  BluetoothPrinterService() {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  final MethodChannel _channel = const MethodChannel(PrinterConfig.channel);
  final StreamController<PrinterConnectionEvent> _changes =
      StreamController<PrinterConnectionEvent>.broadcast();

  @override
  Stream<PrinterConnectionEvent> get connectionChanges => _changes.stream;

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method != 'connectionChanged') return;
    final data = Map<Object?, Object?>.from(call.arguments as Map);
    _changes.add(
      PrinterConnectionEvent(
        connected: data['connected'] == true,
        address: data['address'] as String?,
      ),
    );
  }

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      throw const PrinterException(
        'Printer Bluetooth hanya tersedia di Android.',
      );
    } on PlatformException catch (error) {
      throw PrinterException(switch (error.code) {
        'PERMISSION_DENIED' =>
          'Izin Bluetooth ditolak. Aktifkan izin di pengaturan Android.',
        'BLUETOOTH_OFF' =>
          'Bluetooth belum aktif. Aktifkan Bluetooth lalu coba lagi.',
        'NOT_PAIRED' =>
          'Printer belum dipasangkan di pengaturan Bluetooth Android.',
        'NOT_CONNECTED' => 'Printer belum terhubung. Hubungkan di Pengaturan.',
        _ => error.message ?? 'Koneksi printer gagal. Coba hubungkan ulang.',
      });
    }
  }

  @override
  Future<List<PrinterDevice>> listPairedDevices() async {
    final devices = await _invoke<List<Object?>>('pairedDevices') ?? [];
    return devices.map((value) {
      final data = Map<Object?, Object?>.from(value as Map);
      return PrinterDevice(
        name: data['name'] as String? ?? 'Printer Bluetooth',
        address: data['address'] as String,
      );
    }).toList();
  }

  @override
  Future<void> connect(String address) async =>
      _invoke<void>('connect', {'address': address});

  @override
  Future<void> disconnect() async => _invoke<void>('disconnect');

  @override
  Future<bool> isConnected() async =>
      await _invoke<bool>('isConnected') ?? false;

  @override
  Future<void> write(Uint8List bytes) async => _invoke<void>('write', bytes);

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    _changes.close();
  }
}
