import 'package:flutter/material.dart';

import '../../../core/printer/printer_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/page_heading.dart';
import '../../transactions/models/sale.dart';
import '../../transactions/controllers/transaction_controller.dart';
import '../widgets/ipos_confirmation_dialog.dart';
import '../widgets/receipt_preview.dart';
import '../widgets/receipt_viewer.dart';

// Tanpa state lokal
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller, this.printerManager});

  final TransactionController controller;
  final PrinterManager? printerManager;

  Future<void> _confirmIpos5(BuildContext context, Sale sale) async {
    if (controller.iposStatusFor(sale.id) == Ipos5Status.done) {
      return;
    }
    final employee = await showDialog<IposEmployee>(
      context: context,
      builder: (_) => IposConfirmationDialog(saleId: sale.id),
    );
    if (!context.mounted || employee == null) return;
    controller.confirmIpos5(sale.id, employee);
  }

  Future<void> _deleteSale(BuildContext context, Sale sale) async {
    if (controller.iposStatusFor(sale.id) == Ipos5Status.done) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus nota?'),
        content: Text('Transaksi ${sale.id} akan dihapus dari History.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    controller.deleteSale(sale.id);
  }

  @override
  Widget build(BuildContext context) {
    // Ambil transaksi
    final sales = controller.sales;
    // Susun tampilan
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Widget tetap
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: PageHeading(
            title: 'History transaksi',
            subtitle: 'Pratinjau nota transaksi sementara',
          ),
        ),

        if (sales.isNotEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: Text(
              'Ketuk nota untuk memperbesar. Data tersimpan selama aplikasi terbuka.',
              style: TextStyle(color: appMuted, fontSize: 13),
            ),
          ),

        // Isi sisa layar
        Expanded(
          child: sales.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada transaksi.',
                    style: TextStyle(color: appMuted),
                  ),
                )
              : ListView.separated(
                  // Daftar bersela
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  itemCount: sales.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 24),
                  itemBuilder: (context, index) {
                    final sale = sales[index];
                    final confirmedBy = controller.iposConfirmedBy(sale.id);
                    return ReceiptPreview(
                      key: ValueKey(sale.id),
                      sale: sale,
                      confirmedBy: confirmedBy,
                      onConfirm: confirmedBy == null
                          ? () => _confirmIpos5(context, sale)
                          : null,
                      onDelete: confirmedBy == null
                          ? () => _deleteSale(context, sale)
                          : null,
                      // Buka detail struk
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => ReceiptViewer(
                            sale: sale,
                            confirmedBy: confirmedBy,
                            printerManager: printerManager,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
