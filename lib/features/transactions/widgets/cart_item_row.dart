import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_colors.dart';

class CartItemRow extends StatelessWidget {
  const CartItemRow({
    super.key,
    required this.name,
    required this.category,
    required this.code,
    required this.price,
    required this.quantity,
    required this.subtotal,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  final String name;
  final String category;
  final String code;
  final int price;
  final int quantity;
  final int subtotal;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: appInk,
                    ),
                  ),
                  if (category.isNotEmpty || code.isNotEmpty)
                    Text(
                      [
                        category,
                        code,
                      ].where((value) => value.isNotEmpty).join(' • '),
                      style: const TextStyle(color: appMuted, fontSize: 12),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRemove,
              tooltip: 'Hapus produk',
              icon: const Icon(Icons.delete_outline, color: appMuted),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              '${rupiah(price)} / unit',
              style: const TextStyle(color: appMuted, fontSize: 12),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: appBorder),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onDecrease,
                    tooltip: 'Kurangi jumlah',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.remove, size: 18),
                  ),
                  Text(
                    '$quantity',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: onIncrease,
                    tooltip: 'Tambah jumlah',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.add, size: 18),
                  ),
                ],
              ),
            ),
            Text(
              rupiah(subtotal),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: appInk,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
