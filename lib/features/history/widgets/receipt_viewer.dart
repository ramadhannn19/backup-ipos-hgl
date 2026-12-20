import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/printer/printer_manager.dart';
import '../../../core/printer/printer_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../transactions/models/sale.dart';
import '../../transactions/services/transaction_print_service.dart';
import '../services/receipt_pdf_service.dart';
import 'receipt_paper.dart';

class ReceiptViewer extends StatefulWidget {
  const ReceiptViewer({
    super.key,
    required this.sale,
    this.confirmedBy,
    this.printerManager,
  });

  final Sale sale;
  final IposEmployee? confirmedBy;
  final PrinterManager? printerManager;

  @override
  State<ReceiptViewer> createState() => _ReceiptViewerState();
}

class _ReceiptViewerState extends State<ReceiptViewer> {
  final TransformationController _transform = TransformationController();
  bool _initialized = false;
  bool _sharing = false;
  bool _printing = false;

  Future<void> _sharePdf() async {
    if (_sharing || _printing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await ReceiptPdfService.generate(
        widget.sale,
        confirmedBy: widget.confirmedBy,
      );
      final safeId = widget.sale.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Backup_IPOS_HGL_$safeId.pdf',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuat atau membagikan PDF.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _printBluetooth() async {
    final manager = widget.printerManager;
    if (manager == null || _sharing || _printing) return;
    setState(() => _printing = true);
    try {
      await manager.print(
        TransactionPrintService.build(
          widget.sale,
          confirmedBy: widget.confirmedBy,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nota dikirim ke printer.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _resetZoom();
      _initialized = true;
    }
  }

  void _resetZoom() {
    final width = MediaQuery.sizeOf(context).width;
    final scale = width >= 700 ? 1.5 : math.min(1.2, (width - 16) / 330);
    final left = (width - 330 * scale) / 2;
    _transform.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(left, 24, 0);
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(
      title: const Text('Struk transaksi'),
      backgroundColor: appBackground,
      actions: [
        IconButton(
          onPressed: _resetZoom,
          tooltip: 'Atur ulang zoom',
          icon: const Icon(Icons.center_focus_strong_outlined),
        ),
      ],
    ),
    body: InteractiveViewer(
      transformationController: _transform,
      constrained: false,
      boundaryMargin: const EdgeInsets.all(100),
      minScale: 0.7,
      maxScale: 4,
      child: ReceiptPaper(sale: widget.sale, confirmedBy: widget.confirmedBy),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final manager = widget.printerManager;
                final pdfButton = OutlinedButton.icon(
                  onPressed: _sharing || _printing ? null : _sharePdf,
                  icon: _sharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined),
                  label: Text(_sharing ? 'MEMBUAT PDF...' : 'SHARE PDF'),
                );
                final printButton = FilledButton.icon(
                  onPressed: _sharing || _printing ? null : _printBluetooth,
                  icon: _printing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.print_outlined),
                  label: const Text('Cetak Ulang'),
                );
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (manager != null) ...[
                      AnimatedBuilder(
                        animation: manager,
                        builder: (context, _) => Text(
                          manager.status == PrinterStatus.connected
                              ? 'Printer: ${manager.device?.name ?? 'Terhubung'}'
                              : 'Printer belum terhubung. Hubungkan di Pengaturan.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: appMuted, fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (manager == null)
                      FilledButton.icon(
                        onPressed: _sharing ? null : _sharePdf,
                        icon: _sharing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.share_outlined),
                        label: Text(_sharing ? 'MEMBUAT PDF...' : 'SHARE PDF'),
                      )
                    else if (constraints.maxWidth < 360) ...[
                      pdfButton,
                      const SizedBox(height: 8),
                      printButton,
                    ] else
                      Row(
                        children: [
                          Expanded(child: pdfButton),
                          const SizedBox(width: 12),
                          Expanded(child: printButton),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
