import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/amount_text.dart';
import '../transaction_controller.dart';

class TransactionTotalBar extends StatelessWidget {
  const TransactionTotalBar({
    super.key,
    required this.controller,
    required this.wide,
    required this.onSave,
  });

  final TransactionController controller;
  final bool wide;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: appBorder)),
    ),
    child: wide
        ? Row(
            children: [
              const Text(
                'Grand total',
                style: TextStyle(color: appMuted, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 14),
              AmountText(controller.grandTotal, large: true),
              const Spacer(),
              FilledButton.icon(
                onPressed: controller.cart.isEmpty ? null : onSave,
                icon: const Icon(Icons.check),
                label: const Text('Simpan Transaksi'),
              ),
            ],
          )
        : Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Grand total',
                      style: TextStyle(
                        color: appMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AmountText(controller.grandTotal, large: true),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: controller.cart.isEmpty ? null : onSave,
                  icon: const Icon(Icons.check),
                  label: const Text('Simpan Transaksi'),
                ),
              ),
            ],
          ),
  );
}
