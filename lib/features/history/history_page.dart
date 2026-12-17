import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/page_heading.dart';
import '../transactions/data/sample_sales.dart';
import '../transactions/transaction_controller.dart';
import 'widgets/receipt_preview.dart';
import 'widgets/receipt_viewer.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller});

  final TransactionController controller;

  @override
  Widget build(BuildContext context) {
    final sales = [...controller.sales, ...sampleSales()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: PageHeading(
            title: 'Riwayat transaksi',
            subtitle: 'Pratinjau struk transaksi sementara',
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Text(
            'Ketuk struk untuk memperbesar. Data tersimpan selama aplikasi terbuka.',
            style: TextStyle(color: appMuted, fontSize: 13),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: sales.length,
            separatorBuilder: (context, index) => const SizedBox(height: 24),
            itemBuilder: (context, index) => ReceiptPreview(
              sale: sales[index],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => ReceiptViewer(sale: sales[index]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
