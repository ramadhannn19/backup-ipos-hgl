import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/token_pln_receipt.dart';

class TokenPlnPaper extends StatelessWidget {
  const TokenPlnPaper({super.key, required this.receipt});

  final TokenPlnReceipt receipt;

  @override
  Widget build(BuildContext context) => Container(
    width: 330,
    padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
    decoration: BoxDecoration(
      color: appSurface,
      borderRadius: BorderRadius.circular(4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1F2B2133),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: DefaultTextStyle(
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 12,
        height: 1.4,
        color: appInk,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'HAURGEULIS CELL',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Text(receipt.dateLabel, textAlign: TextAlign.center),
          Text('Jam cetak ${receipt.timeLabel}', textAlign: TextAlign.center),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: appBorder),
          ),
          Text(
            'NOMINAL TOKEN',
            style: TextStyle(color: appMuted, fontSize: 10),
          ),
          Text(
            receipt.nominal,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          const Text(
            'NO. STROOM',
            style: TextStyle(color: appMuted, fontSize: 10),
          ),
          Text(
            receipt.formattedStroomNumber,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 27,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: appBorder),
          ),
          const Text('Terima kasih', textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
