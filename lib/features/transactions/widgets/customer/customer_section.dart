import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../models/sale.dart';
import '../../controllers/transaction_controller.dart';
import '../field_label.dart';

class CustomerSection extends StatefulWidget {
  const CustomerSection({super.key, required this.controller});

  final TransactionController controller;

  @override
  State<CustomerSection> createState() => _CustomerSectionState();
}

class _CustomerSectionState extends State<CustomerSection> {
  late final _name = TextEditingController(
    text: widget.controller.customerName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Pelanggan',
        style: AppTypography.sectionTitle.copyWith(fontSize: 16),
      ),
      const SizedBox(height: 8),
      SegmentedButton<CustomerType>(
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, 44)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          visualDensity: VisualDensity.compact,
        ),
        segments: const [
          ButtonSegment(value: CustomerType.grosir, label: Text('GROSIR')),
          ButtonSegment(value: CustomerType.umum, label: Text('UMUM')),
        ],
        selected: {widget.controller.customerType},
        onSelectionChanged: (selection) =>
            widget.controller.setCustomerType(selection.first),
        showSelectedIcon: false,
      ),
      const SizedBox(height: 12),
      const FieldLabel(label: 'Nama pelanggan', isOptional: true),
      const SizedBox(height: 6),
      TextField(
        controller: _name,
        style: AppTypography.inputValue.copyWith(fontSize: 14),
        textCapitalization: TextCapitalization.words,
        onChanged: widget.controller.setCustomerName,
        decoration: const InputDecoration(
          hintText: 'Contoh : IYAS Cell',
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    ],
  );
}
