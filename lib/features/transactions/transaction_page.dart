import 'package:flutter/material.dart';

import '../../shared/widgets/offline_badge.dart';
import '../../shared/widgets/page_heading.dart';
import 'transaction_controller.dart';
import 'widgets/cart_panel.dart';
import 'widgets/transaction_form.dart';
import 'widgets/transaction_total_bar.dart';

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
      );
      final cart = CartPanel(controller: widget.controller);
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: PageHeading(
              title: 'Transaksi baru',
              subtitle: 'Masukkan harga sesuai transaksi saat ini',
              trailing: wide ? const OfflineBadge() : null,
            ),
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
                      children: [form, const SizedBox(height: 28), cart],
                    ),
                  ),
          ),
          TransactionTotalBar(
            controller: widget.controller,
            wide: wide,
            onSave: _save,
          ),
        ],
      );
    },
  );
}
