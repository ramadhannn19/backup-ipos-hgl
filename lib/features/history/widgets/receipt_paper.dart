import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../transactions/models/cart_item.dart';
import '../../transactions/models/sale.dart';

const _doneOverlayColor = Color(0x8C69F0AE);

class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.sale, this.confirmedBy});

  final Sale sale;
  final IposEmployee? confirmedBy;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        width: 330,
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
        decoration: BoxDecoration(
          color: appSurface,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F2B2133),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: DefaultTextStyle(
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.4,
            color: appInk,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'BACKUP IPOS HGL',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              const Text(
                'NOTA TRANSAKSI SEMENTARA',
                textAlign: TextAlign.center,
                style: TextStyle(color: appMuted, fontSize: 11),
              ),
              const _ReceiptDivider(),
              _ReceiptDetail(label: 'No. transaksi', value: sale.id),
              _ReceiptDetail(
                label: 'Tanggal',
                value: dateTimeLabel(sale.createdAt),
              ),
              _ReceiptDetail(label: 'Pelanggan', value: sale.customer),
              _ReceiptDetail(
                label: 'Jenis',
                value: sale.customerType.name.toUpperCase(),
              ),
              const _ReceiptDivider(),
              for (final item in sale.items) _ReceiptItem(item: item),
              const _ReceiptDivider(),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'GRAND TOTAL',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    rupiah(sale.total),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const _ReceiptDivider(),
              Text(
                confirmedBy == null
                    ? 'Input ulang transaksi ini ke IPOS5\nsetelah server normal.'
                    : 'Sudah diinput ulang ke IPOS5\noleh ${confirmedBy!.label}.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: appMuted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              const Text('Terima kasih', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
      if (confirmedBy != null)
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Transform.rotate(
                angle: -0.14,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.close_rounded,
                      size: 132,
                      color: _doneOverlayColor,
                    ),
                    Text(
                      'DONE!',
                      style: TextStyle(
                        color: _doneOverlayColor,
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _ReceiptDetail extends StatelessWidget {
  const _ReceiptDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _ReceiptItem extends StatelessWidget {
  const _ReceiptItem({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        if (item.category.isNotEmpty || item.code.isNotEmpty)
          Text(
            [
              item.category,
              item.code,
            ].where((value) => value.isNotEmpty).join(' • '),
            style: const TextStyle(color: appMuted, fontSize: 11),
          ),
        Row(
          children: [
            Expanded(
              child: Text('${item.quantity} x ${rupiah(item.unitPrice)}'),
            ),
            const SizedBox(width: 8),
            Text(
              rupiah(item.subtotal),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ReceiptDivider extends StatelessWidget {
  const _ReceiptDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Divider(height: 1, color: appBorder),
  );
}
