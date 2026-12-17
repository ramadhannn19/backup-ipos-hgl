import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../transaction_controller.dart';

class ProductEntryForm extends StatefulWidget {
  const ProductEntryForm({super.key, required this.controller});

  final TransactionController controller;

  @override
  State<ProductEntryForm> createState() => _ProductEntryFormState();
}

class _ProductEntryFormState extends State<ProductEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _price = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  void _addProduct() {
    if (!_formKey.currentState!.validate()) return;
    widget.controller.addProduct(
      name: _name.text,
      code: _code.text,
      quantity: int.parse(_quantity.text),
      unitPrice: int.parse(_price.text),
    );
    _name.clear();
    _code.clear();
    _quantity.text = '1';
    _price.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Tambah produk', style: AppTypography.sectionTitle),
        const SizedBox(height: 5),
        const Text(
          'Harga satuan diisi manual setiap kali transaksi.',
          style: TextStyle(color: appMuted, fontSize: 13),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama produk *',
            hintText: 'Contoh: Charger 20W',
          ),
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Nama produk wajib diisi'
              : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _code,
          decoration: const InputDecoration(
            labelText: 'Kode produk (opsional)',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _quantity,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Jumlah *'),
                validator: (value) =>
                    (int.tryParse(value ?? '') ?? 0) <= 0 ? 'Minimal 1' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Harga satuan *',
                  prefixText: 'Rp ',
                ),
                validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                    ? 'Masukkan harga'
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _addProduct,
          icon: const Icon(Icons.add),
          label: const Text('Tambah ke Keranjang'),
        ),
      ],
    ),
  );
}
