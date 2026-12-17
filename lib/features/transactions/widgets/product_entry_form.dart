import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/product_template_store.dart';
import '../models/product_template.dart';
import '../transaction_controller.dart';
import 'field_label.dart';
import 'manual_product_fields.dart';
import 'product_template_selector.dart';

const _productTypes = ['Voucher', 'Perdana', 'LCD', 'Baterai', 'Aksesoris'];
const _manualProductTypes = {'LCD', 'Baterai', 'Aksesoris'};

class ProductEntryForm extends StatefulWidget {
  const ProductEntryForm({
    super.key,
    required this.controller,
    required this.productTemplates,
  });

  final TransactionController controller;
  final ProductTemplateStore productTemplates;

  @override
  State<ProductEntryForm> createState() => _ProductEntryFormState();
}

class _ProductEntryFormState extends State<ProductEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _code = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _manualQuota = TextEditingController();
  final _manualValidity = TextEditingController();
  String? _selectedType;
  String? _provider;
  int? _templateId;
  bool _isManual = false;
  String? _templateError;

  bool get _isManualProductCategory =>
      _manualProductTypes.contains(_selectedType);
  int get _subtotal =>
      (int.tryParse(_quantity.text) ?? 0) * (int.tryParse(_price.text) ?? 0);

  ProductTemplateCategory? get _templateCategory => switch (_selectedType) {
    'Voucher' => ProductTemplateCategory.voucher,
    'Perdana' => ProductTemplateCategory.perdana,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    widget.productTemplates.addListener(_onTemplatesChanged);
    _quantity.addListener(_onAmountsChanged);
    _price.addListener(_onAmountsChanged);
  }

  void _onAmountsChanged() {
    if (_isManualProductCategory) setState(() {});
  }

  void _onTemplatesChanged() {
    final category = _templateCategory;
    if (category != null &&
        _provider != null &&
        _templateId != null &&
        widget.productTemplates.find(category, _provider!, _templateId!) ==
            null) {
      _templateId = null;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _quantity.removeListener(_onAmountsChanged);
    _price.removeListener(_onAmountsChanged);
    _description.dispose();
    _code.dispose();
    _quantity.dispose();
    _price.dispose();
    _manualQuota.dispose();
    _manualValidity.dispose();
    widget.productTemplates.removeListener(_onTemplatesChanged);
    super.dispose();
  }

  void _addProduct() {
    final category = _templateCategory;
    final manualProduct = _isManualProductCategory;
    if (category != null) {
      if (_provider == null) {
        setState(() => _templateError = 'Pilih provider');
        return;
      }
      if (!_isManual && _templateId == null) {
        setState(() => _templateError = 'Pilih template atau Input Manual');
        return;
      }
    }
    if (!_formKey.currentState!.validate()) return;
    final template =
        category == null || _provider == null || _templateId == null
        ? null
        : widget.productTemplates.find(category, _provider!, _templateId!);
    final name = category != null
        ? _isManual
              ? productTemplateName(
                  category,
                  _provider!,
                  _manualQuota.text,
                  _manualValidity.text,
                )
              : template!.productName
        : _description.text.trim();
    widget.controller.addProduct(
      name: name,
      category: manualProduct ? _selectedType! : '',
      code: manualProduct ? _code.text : '',
      quantity: int.parse(_quantity.text),
      unitPrice: int.parse(_price.text),
    );
    _formKey.currentState!.reset();
    _description.clear();
    _code.clear();
    _quantity.text = '1';
    _price.clear();
    _manualQuota.clear();
    _manualValidity.clear();
    setState(() {
      if (!manualProduct) _selectedType = null;
      _provider = null;
      _templateId = null;
      _isManual = false;
      _templateError = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _selectCategory(String? value) {
    setState(() {
      _selectedType = value;
      _provider = null;
      _templateId = null;
      _isManual = false;
      _templateError = null;
      _description.clear();
      _code.clear();
      _manualQuota.clear();
      _manualValidity.clear();
    });
  }

  void _selectProvider(String value) {
    setState(() {
      _provider = value;
      _templateId = null;
      _isManual = false;
      _templateError = null;
      _manualQuota.clear();
      _manualValidity.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Tambah produk', style: AppTypography.sectionTitle),
        const SizedBox(height: 5),
        const Text(
          'Harga satuan diisi manual setiap kali transaksi.',
          style: TextStyle(color: appMuted, fontSize: 13),
        ),
        const SizedBox(height: 14),
        const FieldLabel(label: 'Jenis produk', isRequired: true),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedType,
          isExpanded: true,
          style: AppTypography.inputValue,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: appPrimary,
          ),
          decoration: const InputDecoration(hintText: 'Pilih jenis produk'),
          items: [
            for (final type in _productTypes)
              DropdownMenuItem(value: type, child: Text(type)),
          ],
          onChanged: _selectCategory,
          validator: (value) => value == null ? 'Pilih jenis produk' : null,
        ),
        if (_templateCategory case final category?) ...[
          ProductTemplateSelector(
            category: category,
            store: widget.productTemplates,
            provider: _provider,
            templateId: _templateId,
            isManual: _isManual,
            quotaController: _manualQuota,
            validityController: _manualValidity,
            onProviderSelected: _selectProvider,
            onTemplateSelected: (id) => setState(() {
              _templateId = id;
              _isManual = false;
              _templateError = null;
            }),
            onManualSelected: () => setState(() {
              _templateId = null;
              _isManual = true;
              _templateError = null;
            }),
          ),
          if (_templateError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _templateError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
        if (_isManualProductCategory)
          ManualProductFields(
            descriptionController: _description,
            codeController: _code,
          ),
        const SizedBox(height: 16),
        Row(
          children: const [
            Expanded(child: FieldLabel(label: 'Jumlah', isRequired: true)),
            SizedBox(width: 12),
            Expanded(
              child: FieldLabel(label: 'Harga satuan', isRequired: true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _quantity,
                style: AppTypography.inputValue,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(),
                validator: (value) =>
                    (int.tryParse(value ?? '') ?? 0) <= 0 ? 'Minimal 1' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _price,
                style: AppTypography.inputValue,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  hintText: '0',
                  prefixText: 'Rp ',
                ),
                validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                    ? 'Masukkan harga'
                    : null,
              ),
            ),
          ],
        ),
        if (_isManualProductCategory) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text('Subtotal', style: TextStyle(color: appMuted)),
              ),
              Text(
                rupiah(_subtotal),
                style: const TextStyle(
                  color: appPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _addProduct,
          icon: const Icon(Icons.add),
          label: const Text('Tambah ke Keranjang'),
        ),
      ],
    ),
  );
}
