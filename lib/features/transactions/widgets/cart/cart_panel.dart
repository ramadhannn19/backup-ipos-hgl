import 'package:flutter/material.dart';

import '../../models/cart_item.dart';
import '../../controllers/transaction_controller.dart';
import 'cart_colors.dart';
import 'cart_item_edit_dialog.dart';
import 'cart_item_row.dart';

class CartPanel extends StatelessWidget {
  const CartPanel({super.key, required this.controller});

  final TransactionController controller;

  Future<void> _editItem(BuildContext context, int index, CartItem item) async {
    final edit = await showDialog<CartItemEdit>(
      context: context,
      builder: (_) => CartItemEditDialog(item: item),
    );
    if (edit == null ||
        (edit.name == item.name && edit.unitPrice == item.unitPrice)) {
      return;
    }
    final current = controller.cart;
    if (index >= current.length || !identical(current[index], item)) return;

    controller.editProduct(index, name: edit.name, unitPrice: edit.unitPrice);
  }

  @override
  Widget build(BuildContext context) {
    final items = controller.cart;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Keranjang',
                style: TextStyle(
                  color: cartInk,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${controller.cartCount} item',
              style: const TextStyle(color: cartMuted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Container(
            color: cartSurface,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
            child: const Column(
              children: [
                Icon(Icons.shopping_cart_outlined, color: cartMuted, size: 27),
                SizedBox(height: 7),
                Text(
                  'Keranjang masih kosong',
                  style: TextStyle(color: cartInk, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Tambahkan produk dari form transaksi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cartMuted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: const BoxDecoration(
              color: cartSurface,
              border: Border(
                top: BorderSide(color: cartLine),
                bottom: BorderSide(color: cartLine),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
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
                    onEdit: () => _editItem(context, index, items[index]),
                    onRemove: () => controller.removeProduct(index),
                  ),
                  if (index < items.length - 1)
                    const Divider(height: 1, color: cartLine),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
