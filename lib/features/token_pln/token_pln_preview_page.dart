import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../core/theme/app_colors.dart';
import 'models/token_pln_receipt.dart';
import 'services/token_pln_pdf_service.dart';
import 'widgets/token_pln_paper.dart';

class TokenPlnPreviewPage extends StatefulWidget {
  const TokenPlnPreviewPage({super.key, required this.receipt});

  final TokenPlnReceipt receipt;

  @override
  State<TokenPlnPreviewPage> createState() => _TokenPlnPreviewPageState();
}

class _TokenPlnPreviewPageState extends State<TokenPlnPreviewPage> {
  late final Future<Uint8List> _pdfBytes = TokenPlnPdfService.generate(
    widget.receipt,
  );
  bool _busy = false;

  Future<void> _runPdfAction(Future<void> Function(Uint8List) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action(await _pdfBytes);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyiapkan struk Token PLN.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _print() => _runPdfAction(
    (bytes) async => Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'Token PLN ${widget.receipt.nominal}',
    ),
  );

  Future<void> _share() => _runPdfAction(
    (bytes) async => Printing.sharePdf(
      bytes: bytes,
      filename:
          'Token_PLN_${widget.receipt.nominal.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf',
    ),
  );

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
            child: Row(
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
                    label: const Text('Cetak'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
