import 'package:backup_ipos_hgl/features/transactions/data/product_template_store.dart';
import 'package:backup_ipos_hgl/features/transactions/models/product_template.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('favorites sort first and stay separate by category and provider', () {
    final store = ProductTemplateStore();
    addTearDown(store.dispose);
    store.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Telkomsel',
      quota: '1 gb',
      validity: '1 h',
    );
    store.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Telkomsel',
      quota: '12 gb',
      validity: '30 h',
    );
    store.add(
      category: ProductTemplateCategory.perdana,
      provider: 'Telkomsel',
      quota: '12 gb',
      validity: '30 h',
    );
    store.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Axis',
      quota: '12 gb',
      validity: '30 h',
    );

    final favorite = store
        .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
        .last;
    store.toggleFavorite(favorite);
    expect(
      store.forProvider(ProductTemplateCategory.voucher, 'Telkomsel').first.id,
      favorite.id,
    );
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .first
          .quota,
      '12 GB',
    );
    expect(
      store
          .forProvider(ProductTemplateCategory.perdana, 'Telkomsel')
          .single
          .isFavorite,
      isFalse,
    );
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Axis')
          .single
          .isFavorite,
      isFalse,
    );

    store.update(favorite, quota: '10 gb', validity: '7 h');
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .first
          .isFavorite,
      isTrue,
    );
    store.toggleFavorite(favorite);
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .first
          .quota,
      '1 GB',
    );
  });

  test('templates are ordered from smallest to largest quota', () {
    final store = ProductTemplateStore();
    addTearDown(store.dispose);

    for (final quota in ['10 GB', '500 MB', '7 GB', '1,5 GB', '1 TB', '1 GB']) {
      store.add(
        category: ProductTemplateCategory.voucher,
        provider: 'Telkomsel',
        quota: quota,
        validity: '1 H',
      );
    }
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .map((item) => item.quota),
      ['500 MB', '1 GB', '1,5 GB', '7 GB', '10 GB', '1 TB'],
    );

    final template = store
        .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
        .firstWhere((item) => item.quota == '10 GB');
    store.update(template, quota: '250 MB', validity: '1 H');
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .first
          .quota,
      '250 MB',
    );
  });

  test('templates are isolated by provider and can be edited or removed', () {
    final store = ProductTemplateStore();
    addTearDown(store.dispose);

    expect(
      store.forProvider(ProductTemplateCategory.voucher, 'Telkomsel'),
      isEmpty,
    );
    store.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Telkomsel',
      quota: '7 GB',
      validity: '1 H',
    );
    store.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Axis',
      quota: '10 GB',
      validity: '7 H',
    );

    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .single
          .productName,
      'VOUCHER TELKOMSEL 7 GB - 1 H',
    );
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Axis')
          .single
          .productName,
      'VOUCHER AXIS 10 GB - 7 H',
    );

    final template = store
        .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
        .single;
    store.update(template, quota: '12 GB', validity: '30 H');
    expect(
      store
          .find(ProductTemplateCategory.voucher, 'Telkomsel', template.id)
          ?.productName,
      'VOUCHER TELKOMSEL 12 GB - 30 H',
    );
    expect(
      store.forProvider(ProductTemplateCategory.voucher, 'Axis').single.quota,
      '10 GB',
    );

    store.remove(template);
    expect(
      store.forProvider(ProductTemplateCategory.voucher, 'Telkomsel'),
      isEmpty,
    );
    expect(
      store.forProvider(ProductTemplateCategory.voucher, 'Axis'),
      hasLength(1),
    );
  });

  test(
    'Perdana templates stay separate from Voucher for the same provider',
    () {
      final store = ProductTemplateStore();
      addTearDown(store.dispose);
      store.add(
        category: ProductTemplateCategory.voucher,
        provider: 'Telkomsel',
        quota: '7 GB',
        validity: '1 H',
      );
      store.add(
        category: ProductTemplateCategory.perdana,
        provider: 'Telkomsel',
        quota: '7 GB',
        validity: '1 H',
      );

      final voucher = store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .single;
      final perdana = store
          .forProvider(ProductTemplateCategory.perdana, 'Telkomsel')
          .single;
      expect(voucher.productName, 'VOUCHER TELKOMSEL 7 GB - 1 H');
      expect(perdana.productName, 'PERDANA TELKOMSEL 7 GB - 1 H');

      store.update(perdana, quota: '10 GB', validity: '7 H');
      expect(
        store
            .forProvider(ProductTemplateCategory.perdana, 'Telkomsel')
            .single
            .productName,
        'PERDANA TELKOMSEL 10 GB - 7 H',
      );
      expect(
        store
            .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
            .single
            .productName,
        'VOUCHER TELKOMSEL 7 GB - 1 H',
      );

      store.remove(perdana);
      expect(
        store.forProvider(ProductTemplateCategory.perdana, 'Telkomsel'),
        isEmpty,
      );
      expect(
        store.forProvider(ProductTemplateCategory.voucher, 'Telkomsel'),
        hasLength(1),
      );
    },
  );
}
