import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../field_label.dart';

class ProductAmountFields extends StatelessWidget {
  const ProductAmountFields({
    super.key,
    required this.quantityController,
    required this.priceController,
    required this.showSubtotal,
  });

  final TextEditingController quantityController;
  final TextEditingController priceController;
  final bool showSubtotal;

  int get _subtotal =>
      (int.tryParse(quantityController.text) ?? 0) *
      (int.tryParse(priceController.text) ?? 0);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      const Row(
        children: [
          Expanded(child: FieldLabel(label: 'Jumlah', isRequired: true)),
          SizedBox(width: 12),
          Expanded(child: FieldLabel(label: 'Harga satuan', isRequired: true)),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: quantityController,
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
              controller: priceController,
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
      if (showSubtotal) ...[
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(
              child: Text('Subtotal', style: TextStyle(color: appMuted)),
            ),
            Text(
              rupiah(_subtotal),
              style: const TextStyle(
                color: appPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    ],
  );
}
