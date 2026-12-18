import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../transactions/models/sale.dart';
import 'receipt_paper.dart';

class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({
    super.key,
    required this.sale,
    required this.onTap,
    this.confirmedBy,
    this.onConfirm,
    this.onDelete,
  });

  final Sale sale;
  final VoidCallback onTap;
  final IposEmployee? confirmedBy;
  final VoidCallback? onConfirm;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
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
                        const Expanded(
                          child: Text(
                            'Struk transaksi',
                            style: TextStyle(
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
                    ReceiptPaper(sale: sale, confirmedBy: confirmedBy),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    confirmedBy == null
                        ? 'BELUM DIINPUT KE IPOS5'
                        : 'DONE · ${confirmedBy!.label}',
                    style: TextStyle(
                      color: confirmedBy == null ? appMuted : appPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (confirmedBy == null)
                  TextButton.icon(
                    onPressed: onConfirm,
                    icon: const Icon(Icons.task_alt_rounded, size: 18),
                    label: const Text('Konfirmasi'),
                  ),
                if (confirmedBy == null && onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Hapus nota',
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
