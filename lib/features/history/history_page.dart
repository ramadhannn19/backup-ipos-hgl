import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/page_heading.dart';
import '../../shared/widgets/sale_tile.dart';
import '../../shared/widgets/surface_panel.dart';
import '../transactions/data/sample_sales.dart';
import '../transactions/models/sale.dart';
import '../transactions/transaction_controller.dart';
import 'widgets/sale_detail_sheet.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller});

  final TransactionController controller;

  @override
  Widget build(BuildContext context) {
    final sales = [...controller.sales, ...sampleSales()];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(
                title: 'Riwayat transaksi',
                subtitle: 'Transaksi saat ini dan data contoh',
              ),
              const SizedBox(height: 8),
              const Text(
                'Data transaksi tersimpan sementara selama aplikasi terbuka.',
                style: TextStyle(color: appMuted, fontSize: 13),
              ),
              const SizedBox(height: 22),
              SurfacePanel(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var index = 0; index < sales.length; index++) ...[
                      SaleTile(
                        sale: sales[index],
                        onTap: () => _showSale(context, sales[index]),
                      ),
                      if (index < sales.length - 1)
                        const Divider(height: 1, color: appBorder),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSale(BuildContext context, Sale sale) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SaleDetailSheet(sale: sale),
    );
  }
}
