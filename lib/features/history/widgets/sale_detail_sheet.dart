import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/amount_text.dart';
import '../../transactions/models/sale.dart';

class SaleDetailSheet extends StatelessWidget {
  const SaleDetailSheet({super.key, required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Detail transaksi',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                '${sale.id} · ${dateTimeLabel(sale.createdAt)}',
                style: const TextStyle(color: appMuted),
              ),
              const SizedBox(height: 4),
              Text(
                'Pelanggan: ${sale.customer} (${sale.customerType.name.toUpperCase()})',
                style: const TextStyle(color: appMuted),
              ),
              if (sale.isSample)
                const Text(
                  'Data contoh',
                  style: TextStyle(
                    color: appGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: 16),
              const Divider(),
              for (final item in sale.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.name} × ${item.quantity}\n${rupiah(item.unitPrice)}/unit',
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                      Text(
                        rupiah(item.subtotal),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              const Divider(),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Grand total',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  AmountText(sale.total, large: true),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
