import 'dart:convert';
import 'dart:typed_data';

import 'printer_config.dart';

class EscPosBuilder {
  EscPosBuilder() {
    _bytes.add([0x1B, 0x40]); // Initialize printer.
  }

  final BytesBuilder _bytes = BytesBuilder();

  void line(String value, {bool centered = false, bool bold = false, bool doubleHeight = false}) {
    _bytes.add([0x1B, 0x61, centered ? 1 : 0]);
    _bytes.add([0x1B, 0x45, bold ? 1 : 0]);
    if (doubleHeight) _bytes.add([0x1B, 0x21, 0x10]);
    for (final part in value.split('\n')) {
      for (final row in _wrap(_ascii(part))) {
        _bytes.add(ascii.encode(row));
        _bytes.addByte(0x0A);
      }
    }
    if (doubleHeight) _bytes.add([0x1B, 0x21, 0x00]);
  }

  void pair(String left, String right, {bool bold = false}) {
    final first = _ascii(left);
    final second = _ascii(right);
    if (first.length + second.length + 1 > PrinterConfig.paperColumns) {
      line(first);
      line(second, bold: bold);
      return;
    }
    line(
      first.padRight(PrinterConfig.paperColumns - second.length) + second,
      bold: bold,
    );
  }

  void rule() => line('-' * PrinterConfig.paperColumns);

  Uint8List finish() {
    _bytes.add([0x1B, 0x45, 0]);
    _bytes.add([0x0A, 0x0A, 0x0A]);
    return _bytes.takeBytes();
  }

  static String _ascii(String value) =>
      value.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');

  static Iterable<String> _wrap(String value) sync* {
    var remaining = value.trim();
    if (remaining.isEmpty) {
      yield '';
      return;
    }
    while (remaining.length > PrinterConfig.paperColumns) {
      final space = remaining.lastIndexOf(' ', PrinterConfig.paperColumns);
      final length = space > 0 ? space : PrinterConfig.paperColumns;
      yield remaining.substring(0, length);
      remaining = remaining.substring(length).trimLeft();
    }
    if (remaining.isNotEmpty) yield remaining;
  }
}
