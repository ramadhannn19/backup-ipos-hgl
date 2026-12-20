import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../models/product_template.dart';

class ProductTemplateTile extends StatelessWidget {
  const ProductTemplateTile({
    super.key,
    required this.template,
    required this.selected,
    required this.onSelected,
    required this.onFavoriteToggle,
  });

  final ProductTemplate template;
  final bool selected;
  final VoidCallback onSelected;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? appPrimarySoft : appSurface,
    shape: RoundedRectangleBorder(
      side: BorderSide(
        color: selected ? appPrimary : appInputBorder,
        width: selected ? 2 : 1.2,
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    child: SizedBox(
      height: 88,
      child: Stack(
        children: [
          Positioned.fill(
            child: InkWell(
              key: ValueKey('template-${template.id}'),
              borderRadius: BorderRadius.circular(12),
              onTap: onSelected,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 42, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'KUOTA',
                      style: TextStyle(
                        color: appMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      template.quota.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: appInk,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'MASA AKTIF',
                      style: TextStyle(
                        color: appMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      template.validity.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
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
          Positioned(
            right: 2,
            top: 2,
            child: IconButton(
              tooltip: template.isFavorite ? 'Hapus favorit' : 'Tambah favorit',
              onPressed: onFavoriteToggle,
              icon: Icon(
                template.isFavorite
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: template.isFavorite ? appPrimary : appMuted,
                size: 21,
              ),
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    ),
  );
}
