enum ProductTemplateCategory {
  voucher('Voucher'),
  perdana('Perdana');

  const ProductTemplateCategory(this.label);

  final String label;
}

class ProductTemplate {
  const ProductTemplate({
    required this.id,
    required this.category,
    required this.provider,
    required this.quota,
    required this.validity,
    this.isFavorite = false,
  });

  final int id;
  final ProductTemplateCategory category;
  final String provider;
  final String quota;
  final String validity;
  final bool isFavorite;

  String get productName =>
      productTemplateName(category, provider, quota, validity);
}

String productTemplateName(
  ProductTemplateCategory category,
  String provider,
  String quota,
  String validity,
) =>
    '${category.label.toUpperCase()} ${provider.toUpperCase()} '
    '${normalizeTemplateText(quota)} - ${normalizeTemplateText(validity)}';

String normalizeTemplateText(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ').toUpperCase();
