import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../field_label.dart';

class ManualProductFields extends StatelessWidget {
  const ManualProductFields({
    super.key,
    required this.descriptionController,
    required this.codeController,
  });

  final TextEditingController descriptionController;
  final TextEditingController codeController;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      const FieldLabel(label: 'Keterangan Produk', isRequired: true),
      const SizedBox(height: 8),
      TextFormField(
        controller: descriptionController,
        style: AppTypography.inputValue,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Masukkan nama atau keterangan produk',
        ),
        validator: (value) => value == null || value.trim().isEmpty
            ? 'Keterangan produk wajib diisi'
            : null,
      ),
      const SizedBox(height: 16),
      const FieldLabel(label: 'Kode Produk', isOptional: true),
      const SizedBox(height: 8),
      TextFormField(
        controller: codeController,
        style: AppTypography.inputValue,
        decoration: const InputDecoration(hintText: 'Masukkan kode jika ada'),
      ),
    ],
  );
}
