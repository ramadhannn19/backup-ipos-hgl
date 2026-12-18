import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import 'cart_colors.dart';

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
    required this.onEdit,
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
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  Widget _actionIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: Icon(icon, size: 18),
    color: cartMuted,
    constraints: const BoxConstraints.tightFor(width: 38, height: 38),
    padding: EdgeInsets.zero,
  );

  Widget _quantityControl() => Container(
    height: 38,
    decoration: BoxDecoration(
      border: Border.all(color: cartLine),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _actionIcon(
          icon: Icons.remove,
          tooltip: 'Kurangi jumlah',
          onPressed: onDecrease,
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: cartInk,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        _actionIcon(
          icon: Icons.add,
          tooltip: 'Tambah jumlah',
          onPressed: onIncrease,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: cartInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            _actionIcon(
              icon: Icons.edit_outlined,
              tooltip: 'Edit produk',
              onPressed: onEdit,
            ),
            _actionIcon(
              icon: Icons.delete_outline,
              tooltip: 'Hapus produk',
              onPressed: onRemove,
            ),
          ],
        ),
        if (category.isNotEmpty || code.isNotEmpty)
          Text(
            [category, code].where((value) => value.isNotEmpty).join(' • '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: cartMuted, fontSize: 11),
          ),
        const SizedBox(height: 2),
        Row(
          children: [
            _quantityControl(),
            const SizedBox(width: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final priceText = Text(
                    '${rupiah(price)} / unit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: cartMuted, fontSize: 11),
                  );
                  final subtotalText = Text(
                    rupiah(subtotal),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: cartGreen,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  );
                  if (constraints.maxWidth < 190) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [priceText, subtotalText],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: priceText),
                      const SizedBox(width: 8),
                      subtotalText,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
