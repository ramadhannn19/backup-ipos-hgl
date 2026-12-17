import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/surface_panel.dart';
import '../transaction_controller.dart';
import 'cart_item_row.dart';

class CartPanel extends StatelessWidget {
  const CartPanel({super.key, required this.controller});

  final TransactionController controller;

  @override
  Widget build(BuildContext context) {
    final items = controller.cart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Keranjang', style: AppTypography.sectionTitle),
            ),
            Text(
              '${controller.cartCount} item',
              style: const TextStyle(color: appMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          SurfacePanel(
            padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
            child: const Column(
              children: [
                Icon(Icons.shopping_cart_outlined, color: appMuted, size: 34),
                SizedBox(height: 12),
                Text(
                  'Keranjang masih kosong',
                  style: TextStyle(fontWeight: FontWeight.w700, color: appInk),
                ),
                SizedBox(height: 4),
                Text(
                  'Tambahkan produk dari form transaksi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: appMuted),
                ),
              ],
            ),
          )
        else
          SurfacePanel(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (var index = 0; index < items.length; index++) ...[
                  CartItemRow(
                    name: items[index].name,
                    category: items[index].category,
                    code: items[index].code,
                    price: items[index].unitPrice,
                    quantity: items[index].quantity,
                    subtotal: items[index].subtotal,
                    onDecrease: () => controller.changeQuantity(
                      index,
                      items[index].quantity - 1,
                    ),
                    onIncrease: () => controller.changeQuantity(
                      index,
                      items[index].quantity + 1,
                    ),
                    onRemove: () => controller.removeProduct(index),
                  ),
                  if (index < items.length - 1)
                    const Divider(height: 1, color: appBorder),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
