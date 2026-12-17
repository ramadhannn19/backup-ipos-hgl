import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/amount_text.dart';
import '../../shared/widgets/offline_badge.dart';
import '../../shared/widgets/page_heading.dart';
import '../../shared/widgets/sale_tile.dart';
import '../../shared/widgets/surface_panel.dart';
import '../transactions/data/sample_sales.dart';
import '../transactions/transaction_controller.dart';
import 'widgets/dashboard_action_banner.dart';
import 'widgets/dashboard_metric.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.controller,
    required this.onNewSale,
    required this.onHistory,
  });

  final TransactionController controller;
  final VoidCallback onNewSale;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final latest = controller.sales.isEmpty ? sampleSales() : controller.sales;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(
                title: 'Backup IPOS HGL',
                subtitle: 'Kasir cadangan untuk saat IPOS5 terganggu',
                trailing: OfflineBadge(),
              ),
              const SizedBox(height: 24),
              DashboardActionBanner(onNewSale: onNewSale),
              const SizedBox(height: 28),
              const Text(
                'Ringkasan hari ini',
                style: AppTypography.sectionTitle,
              ),
              const SizedBox(height: 5),
              const Text(
                'Transaksi yang disimpan dalam sesi aplikasi ini',
                style: TextStyle(color: appMuted, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: DashboardMetric(
                      label: 'Jumlah transaksi',
                      value: Text(
                        '${controller.todaySales.length}',
                        style: AppTypography.metricValue,
                      ),
                      icon: Icons.receipt_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardMetric(
                      label: 'Total transaksi',
                      value: AmountText(controller.todayTotal),
                      icon: Icons.payments_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Transaksi terbaru',
                      style: AppTypography.sectionTitle,
                    ),
                  ),
                  TextButton(
                    onPressed: onHistory,
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              if (controller.sales.isEmpty)
                const Text(
                  'Belum ada transaksi. Berikut contoh tampilan riwayat.',
                  style: TextStyle(color: appMuted, fontSize: 13),
                ),
              const SizedBox(height: 8),
              SurfacePanel(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: latest
                      .take(3)
                      .map((sale) => SaleTile(sale: sale, onTap: onHistory))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
