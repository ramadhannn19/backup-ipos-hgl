import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/printer/printer_manager.dart';
import '../../../core/printer/printer_status.dart';
import '../../../core/theme/app_colors.dart';
import '../models/token_pln_receipt.dart';
import '../services/pln_print_service.dart';
import '../services/token_pln_pdf_service.dart';
import '../widgets/token_pln_paper.dart';

class TokenPlnPreviewPage extends StatefulWidget {
  const TokenPlnPreviewPage({
    super.key,
    required this.receipt,
    required this.printerManager,
  });

  final TokenPlnReceipt receipt;
  final PrinterManager printerManager;

  @override
  State<TokenPlnPreviewPage> createState() => _TokenPlnPreviewPageState();
}

class _TokenPlnPreviewPageState extends State<TokenPlnPreviewPage> {
  late final Future<Uint8List> _pdfBytes = TokenPlnPdfService.generate(
    widget.receipt,
  );
  bool _busy = false;

  Future<void> _runAction(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _print() => _runAction(
    () => widget.printerManager.print(PlnPrintService.build(widget.receipt)),
  );

  Future<void> _share() => _runAction(() async {
    final bytes = await _pdfBytes;
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'Token_PLN_${widget.receipt.nominal.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf',
    );
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(title: const Text('Pratinjau Token PLN')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Center(child: TokenPlnPaper(receipt: widget.receipt)),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: widget.printerManager,
                  builder: (context, _) => Text(
                    widget.printerManager.status == PrinterStatus.connected
                        ? 'Printer: ${widget.printerManager.device?.name ?? 'Terhubung'}'
                        : 'Printer belum terhubung. Hubungkan di Pengaturan.',
                    style: const TextStyle(color: appMuted, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _share,
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('Share PDF'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _print,
                        icon: const Icon(Icons.print_outlined),
                        label: const Text('Cetak BT'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
