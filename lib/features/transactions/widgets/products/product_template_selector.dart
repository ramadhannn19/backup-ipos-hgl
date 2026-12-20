import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/product_template_store.dart';
import '../../models/product_template.dart';
import '../field_label.dart';
import 'product_template_manager.dart';
import 'product_template_tile.dart';

const _compactTemplateCount = 8;

class ProductTemplateSelector extends StatefulWidget {
  const ProductTemplateSelector({
    super.key,
    required this.category,
    required this.store,
    required this.provider,
    required this.templateId,
    required this.isManual,
    required this.quotaController,
    required this.validityController,
    required this.onProviderSelected,
    required this.onTemplateSelected,
    required this.onManualSelected,
  });

  final ProductTemplateCategory category;
  final ProductTemplateStore store;
  final String? provider;
  final int? templateId;
  final bool isManual;
  final TextEditingController quotaController;
  final TextEditingController validityController;
  final ValueChanged<String> onProviderSelected;
  final ValueChanged<int> onTemplateSelected;
  final VoidCallback onManualSelected;

  @override
  State<ProductTemplateSelector> createState() =>
      _ProductTemplateSelectorState();
}

class _ProductTemplateSelectorState extends State<ProductTemplateSelector> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _showAll = false;

  @override
  void didUpdateWidget(covariant ProductTemplateSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category ||
        oldWidget.provider != widget.provider) {
      _searchController.clear();
      _query = '';
      _showAll = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openManager(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ProductTemplateManager(
        category: widget.category,
        provider: widget.provider!,
        store: widget.store,
      ),
    );
  }

  Widget _manualChoice() => Material(
    color: widget.isManual ? appPrimarySoft : appSurface,
    shape: RoundedRectangleBorder(
      side: BorderSide(
        color: widget.isManual ? appPrimary : appInputBorder,
        width: widget.isManual ? 2 : 1.2,
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    child: InkWell(
      key: const ValueKey('manual-template-choice'),
      borderRadius: BorderRadius.circular(12),
      onTap: widget.onManualSelected,
      child: const SizedBox(
        height: 88,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.edit_outlined, color: appPrimary, size: 20),
              SizedBox(height: 4),
              Text(
                'Input Manual',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: appInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _templateChoices(List<ProductTemplate> templates) {
    final matching = _query.isEmpty
        ? templates
        : templates.where((template) {
            return template.quota.toLowerCase().contains(_query) ||
                template.validity.toLowerCase().contains(_query);
          }).toList();
    final visible = _showAll || _query.isNotEmpty
        ? matching
        : matching.take(_compactTemplateCount).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 780
            ? 5
            : constraints.maxWidth >= 620
            ? 4
            : constraints.maxWidth >= 460
            ? 3
            : 2;
        const gap = 8.0;
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (templates.length > _compactTemplateCount ||
                _query.isNotEmpty) ...[
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Cari kuota atau masa aktif',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final template in visible)
                  SizedBox(
                    width: tileWidth,
                    child: ProductTemplateTile(
                      template: template,
                      selected:
                          !widget.isManual && widget.templateId == template.id,
                      onSelected: () => widget.onTemplateSelected(template.id),
                      onFavoriteToggle: () =>
                          widget.store.toggleFavorite(template),
                    ),
                  ),
                SizedBox(width: tileWidth, child: _manualChoice()),
              ],
            ),
            if (_query.isNotEmpty && matching.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Template tidak ditemukan.',
                  style: TextStyle(color: appMuted, fontSize: 12),
                ),
              ),
            if (_query.isEmpty && templates.length > _compactTemplateCount)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  child: Text(
                    _showAll ? 'TAMPILKAN LEBIH SEDIKIT' : 'LIHAT SEMUA',
                  ),
                ),
              ),
            if (templates.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Belum ada template. Gunakan Input Manual atau tambah lewat ikon pengaturan.',
                  style: TextStyle(color: appMuted, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 16),
      const FieldLabel(label: 'Provider', isRequired: true),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final name in ProductTemplateStore.providers)
            ChoiceChip(
              label: Text(name),
              selected: widget.provider == name,
              onSelected: (_) => widget.onProviderSelected(name),
            ),
        ],
      ),
      if (widget.provider != null) ...[
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FieldLabel(
                label: 'Template ${widget.category.label}',
                isRequired: true,
              ),
            ),
            IconButton(
              tooltip: 'Kelola template ${widget.provider}',
              onPressed: () => _openManager(context),
              icon: const Icon(Icons.tune_rounded, color: appPrimary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) => _templateChoices(
            widget.store.forProvider(widget.category, widget.provider!),
          ),
        ),
        if (widget.isManual) ...[
          const SizedBox(height: 14),
          const FieldLabel(label: 'Kuota', isRequired: true),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.quotaController,
            style: AppTypography.inputValue,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Contoh: 50 GB'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Kuota wajib diisi'
                : null,
          ),
          const SizedBox(height: 14),
          const FieldLabel(label: 'Masa aktif', isRequired: true),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.validityController,
            style: AppTypography.inputValue,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Contoh: 1 H'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Masa aktif wajib diisi'
                : null,
          ),
        ],
      ],
    ],
  );
}
