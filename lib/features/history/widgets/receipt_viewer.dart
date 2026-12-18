import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../core/theme/app_colors.dart';
import '../../transactions/models/sale.dart';
import '../services/receipt_pdf_service.dart';
import 'receipt_paper.dart';

class ReceiptViewer extends StatefulWidget {
  const ReceiptViewer({super.key, required this.sale, this.confirmedBy});

  final Sale sale;
  final IposEmployee? confirmedBy;

  @override
  State<ReceiptViewer> createState() => _ReceiptViewerState();
}

class _ReceiptViewerState extends State<ReceiptViewer> {
  final TransformationController _transform = TransformationController();
  bool _initialized = false;
  bool _sharing = false;

  Future<void> _sharePdf() async {
    if (_sharing) return;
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
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _sharing ? null : _sharePdf,
                icon: _sharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(_sharing ? 'MEMBUAT PDF...' : 'SHARE PDF'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
