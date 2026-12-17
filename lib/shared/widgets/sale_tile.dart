import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme/app_colors.dart';
import '../../features/transactions/models/sale.dart';

class SaleTile extends StatelessWidget {
  const SaleTile({super.key, required this.sale, this.onTap});

  final Sale sale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: appGreen,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        sale.customer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: appInk,
                        ),
                      ),
                    ),
                    if (sale.isSample) ...[
                      const SizedBox(width: 7),
                      const Text(
                        'CONTOH',
                        style: TextStyle(
                          color: appMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${dateTimeLabel(sale.createdAt)} · ${sale.itemCount} item',
                  style: const TextStyle(color: appMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rupiah(sale.total),
            style: const TextStyle(fontWeight: FontWeight.w800, color: appInk),
          ),
        ],
      ),
    ),
  );
}
