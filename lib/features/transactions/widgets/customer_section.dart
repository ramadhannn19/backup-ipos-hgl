import 'package:flutter/material.dart';

import '../../../core/theme/app_typography.dart';
import '../models/sale.dart';
import '../transaction_controller.dart';

class CustomerSection extends StatefulWidget {
  const CustomerSection({super.key, required this.controller});

  final TransactionController controller;

  @override
  State<CustomerSection> createState() => _CustomerSectionState();
}

class _CustomerSectionState extends State<CustomerSection> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Pelanggan', style: AppTypography.sectionTitle),
      const SizedBox(height: 12),
      SegmentedButton<CustomerType>(
        segments: const [
          ButtonSegment(value: CustomerType.umum, label: Text('UMUM')),
          ButtonSegment(value: CustomerType.grosir, label: Text('GROSIR')),
        ],
        selected: {widget.controller.customerType},
        onSelectionChanged: (selection) =>
            widget.controller.setCustomerType(selection.first),
        showSelectedIcon: false,
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        onChanged: widget.controller.setCustomerName,
        decoration: const InputDecoration(
          labelText: 'Nama pelanggan (opsional)',
          hintText: 'Kosongkan untuk pelanggan umum',
        ),
      ),
    ],
  );
}
