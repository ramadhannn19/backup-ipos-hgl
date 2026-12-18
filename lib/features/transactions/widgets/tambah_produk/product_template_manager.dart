import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/product_template_store.dart';
import '../../models/product_template.dart';
import 'product_template_editor.dart';

class ProductTemplateManager extends StatelessWidget {
  const ProductTemplateManager({
    super.key,
    required this.category,
    required this.provider,
    required this.store,
  });

  final ProductTemplateCategory category;
  final String provider;
  final ProductTemplateStore store;

  Future<void> _edit(BuildContext context, [ProductTemplate? template]) async {
    final result = await showDialog<ProductTemplateValues>(
      context: context,
      builder: (_) => ProductTemplateEditor(template: template),
    );
    if (result != null) {
      if (template == null) {
        store.add(
          category: category,
          provider: provider,
          quota: result.quota,
          validity: result.validity,
        );
      } else {
        store.update(template, quota: result.quota, validity: result.validity);
      }
    }
  }

  Future<void> _delete(BuildContext context, ProductTemplate template) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus template?'),
        content: Text(
          '${template.quota.toUpperCase()} - ${template.validity.toUpperCase()} akan dihapus dari $provider.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) store.remove(template);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.68,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    category == ProductTemplateCategory.perdana
                        ? 'Template Perdana $provider'
                        : 'Template $provider',
                    style: AppTypography.sectionTitle,
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Text(
              'Template tersimpan sementara selama aplikasi terbuka.',
              style: TextStyle(color: appMuted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: AnimatedBuilder(
                animation: store,
                builder: (context, _) {
                  final templates = store.forProvider(category, provider);
                  if (templates.isEmpty) {
                    return const Center(
                      child: Text('Belum ada template untuk provider ini.'),
                    );
                  }
                  return ListView.separated(
                    itemCount: templates.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final template = templates[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${template.quota.toUpperCase()} - ${template.validity.toUpperCase()}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit template',
                              onPressed: () => _edit(context, template),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Hapus template',
                              onPressed: () => _delete(context, template),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Template'),
            ),
          ],
        ),
      ),
    ),
  );
}
