import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/cart_item.dart';
import 'cart_colors.dart';

typedef CartItemEdit = ({String name, int unitPrice});

class CartItemEditDialog extends StatefulWidget {
  const CartItemEditDialog({super.key, required this.item});

  final CartItem item;

  @override
  State<CartItemEditDialog> createState() => _CartItemEditDialogState();
}

class _CartItemEditDialogState extends State<CartItemEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item.name);
  late final _price = TextEditingController(
    text: widget.item.unitPrice.toString(),
  );

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<CartItemEdit>(context, (
      name: _name.text.trim(),
      unitPrice: int.parse(_price.text),
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Edit produk'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Keterangan produk'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Keterangan wajib diisi'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _price,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Harga satuan',
              prefixText: 'Rp ',
            ),
            validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                ? 'Harga harus lebih dari 0'
                : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: _save,
        style: FilledButton.styleFrom(backgroundColor: cartGreen),
        child: const Text('Simpan'),
      ),
    ],
  );
}
