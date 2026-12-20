import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class TransactionAppBar extends StatelessWidget {
  const TransactionAppBar({super.key, this.onPrint, this.printing = false});

  final VoidCallback? onPrint;
  final bool printing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: appPrimary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Backup IPOS HGL',
            style: TextStyle(
              color: appInk,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ),
        IconButton(
          onPressed: printing ? null : onPrint,
          tooltip: 'Simpan & Cetak Bluetooth',
          icon: printing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.print_outlined),
        ),
      ],
    ),
  );
}
