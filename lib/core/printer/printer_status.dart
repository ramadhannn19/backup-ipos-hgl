enum PrinterStatus { disconnected, connecting, connected }

class PrinterConnectionEvent {
  const PrinterConnectionEvent({required this.connected, this.address});

  final bool connected;
  final String? address;
}
