import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/printer/printer_manager.dart';
import '../../../shared/widgets/page_heading.dart';
import '../../../shared/widgets/surface_panel.dart';
import '../models/token_pln_receipt.dart';
import 'token_pln_preview_page.dart';

class TokenPlnPage extends StatefulWidget {
  const TokenPlnPage({super.key, required this.printerManager});

  final PrinterManager printerManager;

  @override
  State<TokenPlnPage> createState() => _TokenPlnPageState();
}

class _TokenPlnPageState extends State<TokenPlnPage> {
  final _formKey = GlobalKey<FormState>();
  final _nominal = TextEditingController();
  final _stroom = TextEditingController();

  @override
  void dispose() {
    _nominal.dispose();
    _stroom.dispose();
    super.dispose();
  }

  void _showPreview() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final receipt = TokenPlnReceipt(
      nominal: _nominal.text.trim().toUpperCase(),
      stroomNumber: _stroom.text,
      printedAt: DateTime.now(),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TokenPlnPreviewPage(
          receipt: receipt,
          printerManager: widget.printerManager,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeading(
              title: 'Cetak Struk Token PLN',
              subtitle: 'Buat struk token tanpa menyimpan transaksi',
            ),
            const SizedBox(height: 24),
            SurfacePanel(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nominal,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nominal Token',
                        hintText: 'Contoh: 20RB',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Isi nominal token.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _stroom,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 20,
                      decoration: const InputDecoration(
                        labelText: 'No. Stroom',
                        hintText: '20 digit nomor stroom',
                      ),
                      validator: (value) => value?.length == 20
                          ? null
                          : 'No. Stroom harus tepat 20 digit.',
                      onFieldSubmitted: (_) => _showPreview(),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _showPreview,
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text('Cetak'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
