import 'package:flutter/foundation.dart';

import '../models/product_template.dart';
import 'transaction_repository.dart';

class ProductTemplateStore extends ChangeNotifier {
  ProductTemplateStore({TransactionRepository? repository})
    : _repository = repository {
    if (repository != null) {
      for (final template in repository.loadTemplates()) {
        (_templates[(template.category, template.provider)] ??= []).add(
          template,
        );
        if (template.id >= _nextId) _nextId = template.id + 1;
      }
    }
  }

  final TransactionRepository? _repository;
  static final _quotaPattern = RegExp(
    r'^\s*(\d+(?:[.,]\d+)?)\s*(KB|MB|GB|TB)\b',
    caseSensitive: false,
  );

  static const providers = [
    'Telkomsel',
    'Axis',
    'XL',
    'Indosat',
    'Tri',
    'Smartfren',
    'By.U',
  ];

  final Map<(ProductTemplateCategory, String), List<ProductTemplate>>
  _templates = {};
  int _nextId = 1;

  List<ProductTemplate> forProvider(
    ProductTemplateCategory category,
    String provider,
  ) {
    final templates = List<ProductTemplate>.of(
      _templates[(category, provider)] ?? const <ProductTemplate>[],
    )..sort(_compareByPreference);
    return List.unmodifiable(templates);
  }

  static int _compareByPreference(ProductTemplate a, ProductTemplate b) {
    if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
    return _compareByQuota(a, b);
  }

  static int _compareByQuota(ProductTemplate a, ProductTemplate b) {
    final aSize = _quotaInMb(a.quota);
    final bSize = _quotaInMb(b.quota);
    if (aSize != null && bSize != null) {
      final comparison = aSize.compareTo(bSize);
      if (comparison != 0) return comparison;
    } else if (aSize != null) {
      return -1;
    } else if (bSize != null) {
      return 1;
    } else {
      final comparison = a.quota.toLowerCase().compareTo(b.quota.toLowerCase());
      if (comparison != 0) return comparison;
    }
    return a.id.compareTo(b.id);
  }

  static double? _quotaInMb(String quota) {
    final match = _quotaPattern.firstMatch(quota);
    if (match == null) return null;
    final amount = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (amount == null) return null;
    return switch (match.group(2)!.toUpperCase()) {
      'KB' => amount / 1024,
      'MB' => amount,
      'GB' => amount * 1024,
      'TB' => amount * 1024 * 1024,
      _ => null,
    };
  }

  ProductTemplate? find(
    ProductTemplateCategory category,
    String provider,
    int id,
  ) {
    for (final template in forProvider(category, provider)) {
      if (template.id == id) return template;
    }
    return null;
  }

  void add({
    required ProductTemplateCategory category,
    required String provider,
    required String quota,
    required String validity,
  }) {
    _validate(provider, quota, validity);
    final template = ProductTemplate(
      id: _nextId++,
      category: category,
      provider: provider,
      quota: normalizeTemplateText(quota),
      validity: normalizeTemplateText(validity),
    );
    _repository?.saveTemplate(template);
    (_templates[(category, provider)] ??= []).add(template);
    notifyListeners();
  }

  void update(
    ProductTemplate template, {
    required String quota,
    required String validity,
  }) {
    _validate(template.provider, quota, validity);
    final list = _templates[(template.category, template.provider)];
    if (list == null) return;
    final index = list.indexWhere((item) => item.id == template.id);
    if (index < 0) return;
    final updated = ProductTemplate(
      id: template.id,
      category: template.category,
      provider: template.provider,
      quota: normalizeTemplateText(quota),
      validity: normalizeTemplateText(validity),
      isFavorite: list[index].isFavorite,
    );
    _repository?.saveTemplate(updated);
    list[index] = updated;
    notifyListeners();
  }

  void toggleFavorite(ProductTemplate template) {
    final list = _templates[(template.category, template.provider)];
    if (list == null) return;
    final index = list.indexWhere((item) => item.id == template.id);
    if (index < 0) return;
    final current = list[index];
    final updated = ProductTemplate(
      id: current.id,
      category: current.category,
      provider: current.provider,
      quota: current.quota,
      validity: current.validity,
      isFavorite: !current.isFavorite,
    );
    _repository?.saveTemplate(updated);
    list[index] = updated;
    notifyListeners();
  }

  void remove(ProductTemplate template) {
    final list = _templates[(template.category, template.provider)];
    if (list == null) return;
    final before = list.length;
    if (list.any((item) => item.id == template.id)) {
      _repository?.deleteTemplate(template.id);
    }
    list.removeWhere((item) => item.id == template.id);
    if (list.length != before) notifyListeners();
  }

  void _validate(String provider, String quota, String validity) {
    if (!providers.contains(provider) ||
        quota.trim().isEmpty ||
        validity.trim().isEmpty) {
      throw ArgumentError('Provider, kuota, dan masa aktif wajib valid.');
    }
  }
}
