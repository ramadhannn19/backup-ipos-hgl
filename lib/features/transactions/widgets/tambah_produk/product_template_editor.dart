import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/product_template.dart';

typedef ProductTemplateValues = ({String quota, String validity});

final _upperCaseFormatter = TextInputFormatter.withFunction(
  (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
);

class ProductTemplateEditor extends StatefulWidget {
  const ProductTemplateEditor({super.key, this.template});

  final ProductTemplate? template;

  @override
  State<ProductTemplateEditor> createState() => _ProductTemplateEditorState();
}

class _ProductTemplateEditorState extends State<ProductTemplateEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _quota = TextEditingController(text: widget.template?.quota);
  late final _validity = TextEditingController(text: widget.template?.validity);

  @override
  void dispose() {
    _quota.dispose();
    _validity.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<ProductTemplateValues>(context, (
      quota: _quota.text.trim(),
      validity: _validity.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.template == null ? 'Tambah template' : 'Edit template'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _quota,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [_upperCaseFormatter],
            decoration: const InputDecoration(
              labelText: 'Kuota',
              hintText: 'Contoh: 7 GB',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Kuota wajib diisi'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _validity,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [_upperCaseFormatter],
            decoration: const InputDecoration(
              labelText: 'Masa aktif',
              hintText: 'Contoh: 1 H',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Masa aktif wajib diisi'
                : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(onPressed: _save, child: const Text('Simpan')),
    ],
  );
}
