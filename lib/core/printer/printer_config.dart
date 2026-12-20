class PrinterConfig {
  const PrinterConfig._();

  static const channel = 'backup_ipos_hgl/bluetooth_printer';
  static const paperColumns = 32;
}

class PrinterDevice {
  const PrinterDevice({required this.name, required this.address});

  final String name;
  final String address;
}
