import 'dart:typed_data';

import '../../../core/printer/esc_pos_builder.dart';
import '../models/token_pln_receipt.dart';

class PlnPrintService {
  const PlnPrintService._();

  static Uint8List build(TokenPlnReceipt receipt) {
    final printer = EscPosBuilder()
      ..line('HAURGEULIS CELL', centered: true, bold: true)
      ..line(receipt.dateLabel, centered: true)
      ..line('Jam cetak ${receipt.timeLabel}', centered: true)
      ..rule()
      ..line('NOMINAL TOKEN')
      ..line(receipt.nominal, bold: true)
      ..line('NO. STROOM')
      ..line(receipt.formattedStroomNumber, bold: true, doubleHeight: true)
      ..rule()
      ..line('Terima kasih', centered: true);
    return printer.finish();
  }
}
