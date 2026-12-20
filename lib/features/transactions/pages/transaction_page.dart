import 'package:flutter/material.dart';

import '../../../core/printer/printer_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../data/product_template_store.dart';
import '../models/sale.dart';
import '../services/transaction_print_service.dart';
import '../controllers/transaction_controller.dart';
import '../widgets/app_bar/transaction_app_bar.dart';
import '../widgets/cart/cart_panel.dart';
import '../widgets/transaction_form.dart';
import '../widgets/cart/transaction_total_bar.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({
    super.key,
    required this.controller,
    required this.printerManager,
    required this.onSaved,
  });

  final TransactionController controller;
  final PrinterManager printerManager;
  final VoidCallback onSaved;

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  int _formVersion = 0;
  bool _printing = false;
  late final ProductTemplateStore _productTemplates = ProductTemplateStore(
    repository: widget.controller.repository,
  );

  @override
  void dispose() {
    _productTemplates.dispose();
    super.dispose();
  }

  void _save() {
    if (_printing) return;
    try {
      if (widget.controller.saveSale() == null) return;
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaksi gagal disimpan: $error')),
      );
      return;
    }
    setState(() => _formVersion++);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi tersimpan di perangkat ini.')),
    );
    widget.onSaved();
  }

  Future<void> _saveAndPrint() async {
    if (_printing) return;
    setState(() => _printing = true);
    Sale? sale;
    try {
      await widget.printerManager.ensureConnected();
      if (!mounted) return;
      sale = widget.controller.saveSale();
      if (sale == null) return;
      setState(() => _formVersion++);
      await widget.printerManager.print(TransactionPrintService.build(sale));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi tersimpan dan dikirim ke printer.'),
        ),
      );
      widget.onSaved();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sale == null
                ? error.toString()
                : 'Transaksi tersimpan, tetapi cetak gagal: $error',
          ),
        ),
      );
      if (sale != null) widget.onSaved();
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 700;
      final form = TransactionForm(
        key: ValueKey(_formVersion),
        controller: widget.controller,
        productTemplates: _productTemplates,
      );
      final cart = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CartPanel(controller: widget.controller),
          const SizedBox(height: 10),
          TransactionTotalBar(
            controller: widget.controller,
            wide: constraints.maxWidth >= 1200,
            onSave: _save,
            printing: _printing,
          ),
        ],
      );
      return Column(
        children: [
          TransactionAppBar(
            onPrint: widget.controller.cart.isEmpty ? null : _saveAndPrint,
            printing: _printing,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, color: appBorder),
          ),
          Expanded(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 10, 20),
                          child: form,
                        ),
                      ),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: appBorder,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(10, 8, 20, 20),
                          child: cart,
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        form,
                        const SizedBox(height: 20),
                        const Divider(height: 1, color: appBorder),
                        const SizedBox(height: 20),
                        cart,
                      ],
                    ),
                  ),
          ),
        ],
      );
    },
  );
}
