import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/formatters.dart';
import '../../transactions/models/cart_item.dart';
import '../../transactions/models/sale.dart';

class ReceiptPdfService {
  const ReceiptPdfService._();

  static Future<Uint8List> generate(
    Sale sale, {
    IposEmployee? confirmedBy,
  }) async {
    final regularFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansMono-Regular.ttf'),
    );
    final boldFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansMono-Bold.ttf'),
    );
    final document = pw.Document(
      title: 'Nota ${sale.id}',
      author: 'Backup IPOS HGL',
    );
    document.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          58 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 4 * PdfPageFormat.mm,
        ),
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (context) => pw.DefaultTextStyle.merge(
          style: const pw.TextStyle(fontSize: 8),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text(
                'BACKUP IPOS HGL',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'NOTA TRANSAKSI SEMENTARA',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 7),
              ),
              _divider(),
              _detail('No. transaksi', sale.id),
              _detail('Tanggal', dateTimeLabel(sale.createdAt)),
              _detail('Pelanggan', sale.customer),
              _detail('Jenis', sale.customerType.name.toUpperCase()),
              _divider(),
              for (final item in sale.items) _item(item),
              _divider(),
              pw.Row(
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      'GRAND TOTAL',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Text(
                    rupiah(sale.total),
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              _divider(),
              if (confirmedBy != null) ...[
                pw.Text(
                  'DONE!',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
              ],
              pw.Text(
                confirmedBy == null
                    ? 'Input ulang transaksi ini ke IPOS5\nsetelah server normal.'
                    : 'Sudah diinput ulang ke IPOS5\noleh ${confirmedBy.label}.',
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 7),
              ),
              pw.SizedBox(height: 9),
              pw.Text('Terima kasih', textAlign: pw.TextAlign.center),
            ],
          ),
        ),
      ),
    );
    return document.save();
  }

  static pw.Widget _divider() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 7),
    child: pw.Divider(thickness: 0.5),
  );

  static pw.Widget _detail(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: 58, child: pw.Text(label)),
        pw.SizedBox(width: 4),
        pw.Expanded(
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  static pw.Widget _item(CartItem item) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 9),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(item.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        if (item.category.isNotEmpty || item.code.isNotEmpty)
          pw.Text(
            [
              item.category,
              item.code,
            ].where((value) => value.isNotEmpty).join(' | '),
            style: const pw.TextStyle(fontSize: 7),
          ),
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text('${item.quantity} x ${rupiah(item.unitPrice)}'),
            ),
            pw.Text(
              rupiah(item.subtotal),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ],
    ),
  );
}
