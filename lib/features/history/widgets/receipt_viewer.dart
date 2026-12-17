import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../transactions/models/sale.dart';
import 'receipt_paper.dart';

class ReceiptViewer extends StatefulWidget {
  const ReceiptViewer({super.key, required this.sale});

  final Sale sale;

  @override
  State<ReceiptViewer> createState() => _ReceiptViewerState();
}

class _ReceiptViewerState extends State<ReceiptViewer> {
  final TransformationController _transform = TransformationController();
  bool _initialized = false;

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
      child: ReceiptPaper(sale: widget.sale),
    ),
  );
}
