import 'dart:typed_data';

import '../../../core/formatters.dart';
import '../../../core/printer/esc_pos_builder.dart';
import '../models/sale.dart';

class TransactionPrintService {
  const TransactionPrintService._();

  static Uint8List build(Sale sale, {IposEmployee? confirmedBy}) {
    final printer = EscPosBuilder()
      ..line('BACKUP IPOS HGL', centered: true, bold: true)
      ..line('NOTA TRANSAKSI SEMENTARA', centered: true)
      ..rule()
      ..line('No. transaksi ${sale.id}')
      ..line('Tanggal ${dateTimeLabel(sale.createdAt)}')
      ..line('Pelanggan ${sale.customer}')
      ..line('Jenis ${sale.customerType.name.toUpperCase()}')
      ..rule();

    for (final item in sale.items) {
      printer.line(item.name, bold: true);
      final details = [
        item.category,
        item.code,
      ].where((value) => value.isNotEmpty).join(' | ');
      if (details.isNotEmpty) printer.line(details);
      printer.pair(
        '${item.quantity} x ${rupiah(item.unitPrice)}',
        rupiah(item.subtotal),
      );
    }

    printer
      ..rule()
      ..pair('GRAND TOTAL', rupiah(sale.total), bold: true)
      ..rule();
    if (confirmedBy != null) printer.line('DONE!', centered: true, bold: true);
    printer
      ..line(
        confirmedBy == null
            ? 'Input ulang transaksi ini ke IPOS5 setelah server normal.'
            : 'Sudah diinput ulang ke IPOS5 oleh ${confirmedBy.label}.',
        centered: true,
      )
      ..line('Terima kasih', centered: true);
    return printer.finish();
  }
}
