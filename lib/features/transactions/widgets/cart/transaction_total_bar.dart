import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../controllers/transaction_controller.dart';
import 'cart_colors.dart';

class TransactionTotalBar extends StatelessWidget {
  const TransactionTotalBar({
    super.key,
    required this.controller,
    required this.wide,
    required this.onSave,
    this.printing = false,
  });

  final TransactionController controller;
  final bool wide;
  final VoidCallback onSave;
  final bool printing;

  Widget _total() => Text(
    rupiah(controller.grandTotal),
    style: TextStyle(
      color: cartGreen,
      fontSize: wide ? 22 : 20,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final saveButton = FilledButton.icon(
      onPressed: controller.cart.isEmpty || printing ? null : onSave,
      style: FilledButton.styleFrom(
        backgroundColor: cartGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      icon: const Icon(Icons.check, size: 18),
      label: const Text('Simpan Transaksi', style: TextStyle(fontSize: 14)),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: cartSurface,
        border: Border(top: BorderSide(color: cartLine)),
      ),
      child: Row(
        children: [
          Expanded(
            child: wide
                ? Row(
                    children: [
                      const Text(
                        'Grand total',
                        style: TextStyle(
                          color: cartMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _total(),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Grand total',
                        style: TextStyle(
                          color: cartMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: _total(),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 12),
          saveButton,
        ],
      ),
    );
  }
}
