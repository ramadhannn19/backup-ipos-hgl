import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../transaction_controller.dart';
import 'field_label.dart';

const _productTypes = ['Voucher', 'Perdana', 'LCD', 'Aksesoris'];

class ProductEntryForm extends StatefulWidget {
  const ProductEntryForm({super.key, required this.controller});

  final TransactionController controller;

  @override
  State<ProductEntryForm> createState() => _ProductEntryFormState();
}

class _ProductEntryFormState extends State<ProductEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _price = TextEditingController();
  String? _selectedType;

  @override
  void dispose() {
    _code.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  void _addProduct() {
    if (!_formKey.currentState!.validate()) return;
    widget.controller.addProduct(
      name: _selectedType!,
      code: _code.text,
      quantity: int.parse(_quantity.text),
      unitPrice: int.parse(_price.text),
    );
    _code.clear();
    _quantity.text = '1';
    _price.clear();
    _formKey.currentState!.reset();
    setState(() => _selectedType = null);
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
        const FieldLabel(label: 'Kode produk', isOptional: true),
        const SizedBox(height: 8),
        TextFormField(
          controller: _code,
          style: AppTypography.inputValue,
          decoration: const InputDecoration(hintText: 'Masukkan kode jika ada'),
        ),
        const SizedBox(height: 16),
        const FieldLabel(label: 'Jenis produk', isRequired: true),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedType,
          isExpanded: true,
          style: AppTypography.inputValue,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: appPrimary,
          ),
          decoration: const InputDecoration(hintText: 'Pilih jenis produk'),
          items: [
            for (final type in _productTypes)
              DropdownMenuItem(value: type, child: Text(type)),
          ],
          onChanged: (value) => setState(() => _selectedType = value),
          validator: (value) => value == null ? 'Pilih jenis produk' : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: const [
            Expanded(child: FieldLabel(label: 'Jumlah', isRequired: true)),
            SizedBox(width: 12),
            Expanded(
              child: FieldLabel(label: 'Harga satuan', isRequired: true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _quantity,
                style: AppTypography.inputValue,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(),
                validator: (value) =>
                    (int.tryParse(value ?? '') ?? 0) <= 0 ? 'Minimal 1' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _price,
                style: AppTypography.inputValue,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  hintText: '0',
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
