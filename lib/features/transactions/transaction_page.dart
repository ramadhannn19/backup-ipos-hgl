import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'data/product_template_store.dart';
import 'transaction_controller.dart';
import 'widgets/app_bar/transaction_app_bar.dart';
import 'widgets/keranjang/cart_panel.dart';
import 'widgets/transaction_form.dart';
import 'widgets/keranjang/transaction_total_bar.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({
    super.key,
    required this.controller,
    required this.onSaved,
  });

  final TransactionController controller;
  final VoidCallback onSaved;

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  int _formVersion = 0;
  final ProductTemplateStore _productTemplates = ProductTemplateStore();

  @override
  void dispose() {
    _productTemplates.dispose();
    super.dispose();
  }

  void _save() {
    if (widget.controller.saveSale() == null) return;
    setState(() => _formVersion++);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi tersimpan sementara dalam sesi ini.'),
      ),
    );
    widget.onSaved();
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
            wide: wide,
            onSave: _save,
          ),
        ],
      );
      return Column(
        children: [
          const TransactionAppBar(),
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
