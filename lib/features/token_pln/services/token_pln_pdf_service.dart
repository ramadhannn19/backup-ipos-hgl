import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/token_pln_receipt.dart';

class TokenPlnPdfService {
  const TokenPlnPdfService._();

  static Future<Uint8List> generate(TokenPlnReceipt receipt) async {
    final regularFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansMono-Regular.ttf'),
    );
    final boldFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansMono-Bold.ttf'),
    );
    final document = pw.Document(
      title: 'Token PLN ${receipt.nominal}',
      author: 'Backup IPOS HGL',
    );
    document.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          58 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 3 * PdfPageFormat.mm,
        ),
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (context) => pw.DefaultTextStyle.merge(
          style: const pw.TextStyle(fontSize: 8),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text(
                'HAURGEULIS CELL',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(receipt.dateLabel, textAlign: pw.TextAlign.center),
              pw.Text(
                'Jam cetak ${receipt.timeLabel}',
                textAlign: pw.TextAlign.center,
              ),
              _divider(),
              pw.Text('NOMINAL TOKEN', style: const pw.TextStyle(fontSize: 7)),
              pw.Text(
                receipt.nominal,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('NO. STROOM', style: const pw.TextStyle(fontSize: 7)),
              pw.Text(
                receipt.formattedStroomNumber,
                softWrap: true,
                style: pw.TextStyle(font: boldFont, fontSize: 13),
              ),
              _divider(),
              pw.Text('Terima kasih', textAlign: pw.TextAlign.center),
            ],
          ),
        ),
      ),
    );
    return document.save();
  }

  static pw.Widget _divider() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 9),
    child: pw.Divider(thickness: 0.5),
  );
}
