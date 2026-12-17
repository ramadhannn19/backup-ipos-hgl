import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class DashboardActionBanner extends StatelessWidget {
  const DashboardActionBanner({super.key, required this.onNewSale});

  final VoidCallback onNewSale;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: appGreen,
      borderRadius: BorderRadius.circular(18),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 520;
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Siap melayani transaksi',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Catat penjualan tanpa menunggu server kembali normal.',
              style: TextStyle(color: Color(0xFFE3F3EA)),
            ),
          ],
        );
        final button = FilledButton.icon(
          onPressed: onNewSale,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: appGreen,
          ),
          icon: const Icon(Icons.add),
          label: const Text('Transaksi Baru'),
        );
        return narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [text, const SizedBox(height: 18), button],
              )
            : Row(
                children: [
                  Expanded(child: text),
                  const SizedBox(width: 20),
                  button,
                ],
              );
      },
    ),
  );
}
