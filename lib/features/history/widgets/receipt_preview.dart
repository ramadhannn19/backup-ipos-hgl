import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../transactions/models/sale.dart';
import 'receipt_paper.dart';

class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({super.key, required this.sale, required this.onTap});

  final Sale sale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Semantics(
        button: true,
        label: 'Perbesar struk ${sale.id}',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sale.isSample ? 'Contoh struk' : 'Struk transaksi',
                        style: const TextStyle(
                          color: appInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(Icons.zoom_in, color: appPrimary, size: 20),
                    const SizedBox(width: 4),
                    const Text(
                      'Perbesar',
                      style: TextStyle(color: appPrimary, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ReceiptPaper(sale: sale),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
