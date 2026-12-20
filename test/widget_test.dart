import 'package:backup_ipos_hgl/app/backup_app.dart';
import 'package:backup_ipos_hgl/features/history/widgets/receipt_preview.dart';
import 'package:backup_ipos_hgl/features/transactions/data/product_template_store.dart';
import 'package:backup_ipos_hgl/features/transactions/models/product_template.dart';
import 'package:backup_ipos_hgl/features/transactions/models/sale.dart';
import 'package:backup_ipos_hgl/features/transactions/widgets/tambah_produk/product_template_manager.dart';
import 'package:backup_ipos_hgl/features/transactions/widgets/tambah_produk/product_template_selector.dart';
import 'package:backup_ipos_hgl/features/transactions/widgets/tambah_produk/product_template_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home is ready for a new transaction', (tester) async {
    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.text('Backup IPOS HGL'), findsOneWidget);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);
    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.text('Kode produk'), findsNothing);
    final customerType = tester.widget<SegmentedButton<CustomerType>>(
      find.byType(SegmentedButton<CustomerType>),
    );
    expect(customerType.selected, {CustomerType.grosir});
    expect(
      tester.getTopLeft(find.text('GROSIR')).dx,
      lessThan(tester.getTopLeft(find.text('UMUM')).dx),
    );
  });

  testWidgets('adds a product and saves a temporary transaction', (
    tester,
  ) async {
    await tester.pumpWidget(const BackupIposHglApp());

    await tester.enterText(find.byType(TextField).first, 'Toko HGL');
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Perdana'), findsOneWidget);
    expect(find.text('LCD'), findsOneWidget);
    expect(find.text('Baterai'), findsOneWidget);
    expect(find.text('Aksesoris'), findsOneWidget);
    await tester.tap(find.text('LCD').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'LCD Samsung A12');
    await tester.enterText(find.byType(TextFormField).at(3), '20000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();

    expect(find.text('LCD Samsung A12'), findsOneWidget);
    expect(find.text('Rp20.000'), findsWidgets);

    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat transaksi'), findsOneWidget);
    expect(find.text('Toko HGL'), findsOneWidget);
    expect(find.text('Rp20.000'), findsWidgets);

    await tester.tap(find.byType(ReceiptPreview).first);
    await tester.pumpAndSettle();
    final zoomViewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(
      zoomViewer.transformationController!.value.entry(0, 0),
      greaterThan(1),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    final customerType = tester.widget<SegmentedButton<CustomerType>>(
      find.byType(SegmentedButton<CustomerType>),
    );
    expect(customerType.selected, {CustomerType.grosir});
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );
  });

  testWidgets('uses phone navigation on a narrow display', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada transaksi.'), findsOneWidget);
    expect(find.byType(ReceiptPreview), findsNothing);
  });

  testWidgets('places form and cart side by side on a tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Keranjang')).dx,
      greaterThan(tester.getTopLeft(find.text('Tambah produk')).dx),
    );
  });

  testWidgets('voucher templates are provider-specific and selected for sale', (
    tester,
  ) async {
    await tester.pumpWidget(const BackupIposHglApp());

    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voucher').last);
    await tester.pumpAndSettle();

    expect(find.text('Telkomsel'), findsOneWidget);
    expect(find.text('Template Voucher'), findsNothing);
    await tester.ensureVisible(find.text('Telkomsel'));
    await tester.tap(find.text('Telkomsel'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byTooltip('Kelola template Telkomsel'));
    await tester.tap(find.byTooltip('Kelola template Telkomsel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Template'));
    await tester.pumpAndSettle();
    final editorFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(editorFields.at(0), '7 GB');
    await tester.enterText(editorFields.at(1), '1 H');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('7 GB - 1 H'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit template'));
    await tester.pumpAndSettle();
    await tester.enterText(editorFields.at(0), '10 GB');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('10 GB - 1 H'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Axis'));
    await tester.tap(find.text('Axis'));
    await tester.pumpAndSettle();
    expect(find.text('10 GB'), findsNothing);
    await tester.tap(find.text('Telkomsel'));
    await tester.pumpAndSettle();
    expect(find.text('10 GB'), findsOneWidget);
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih template atau Input Manual'), findsOneWidget);

    await tester.ensureVisible(find.text('10 GB'));
    await tester.tap(find.text('10 GB'));
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perdana').last);
    await tester.pumpAndSettle();
    expect(find.text('10 GB'), findsNothing);
    expect(find.textContaining('Template Perdana'), findsNothing);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voucher').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Telkomsel'));
    await tester.tap(find.text('Telkomsel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih template atau Input Manual'), findsOneWidget);

    await tester.ensureVisible(find.text('10 GB'));
    await tester.tap(find.text('10 GB'));
    await tester.enterText(find.byType(TextFormField).at(1), '20000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('VOUCHER TELKOMSEL 10 GB - 1 H'), findsOneWidget);
    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('VOUCHER TELKOMSEL 10 GB - 1 H'), findsWidgets);
  });

  testWidgets('template can be deleted from manager', (tester) async {
    final store = ProductTemplateStore();
    addTearDown(store.dispose);
    store.add(
      category: ProductTemplateCategory.voucher,
      provider: 'Telkomsel',
      quota: '7 gb',
      validity: '1 h',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductTemplateManager(
            category: ProductTemplateCategory.voucher,
            provider: 'Telkomsel',
            store: store,
          ),
        ),
      ),
    );
    expect(find.text('7 GB - 1 H'), findsOneWidget);
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .single
          .quota,
      '7 GB',
    );
    await tester.tap(find.byTooltip('Hapus template'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(
      store.forProvider(ProductTemplateCategory.voucher, 'Telkomsel'),
      isEmpty,
    );
    expect(find.text('Belum ada template untuk provider ini.'), findsOneWidget);
  });

  testWidgets('manual voucher does not create a template', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voucher').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tri'));
    await tester.tap(find.text('Tri'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Input Manual'));
    await tester.tap(find.text('Input Manual'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '50 GB');
    await tester.enterText(find.byType(TextFormField).at(1), '30 H');
    await tester.enterText(find.byType(TextFormField).at(3), '50000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Voucher Tri 50 GB - 30 H'), findsOneWidget);
    expect(find.text('50 GB'), findsNothing);
  });

  testWidgets('Perdana template creates a product without product code', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BackupIposHglApp());
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perdana').last);
    await tester.pumpAndSettle();
    expect(find.text('Kode produk'), findsNothing);
    expect(find.textContaining('Template Perdana'), findsNothing);
    await tester.ensureVisible(find.text('Telkomsel'));
    await tester.tap(find.text('Telkomsel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Template Perdana'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Kelola template Telkomsel'));
    await tester.tap(find.byTooltip('Kelola template Telkomsel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Template'));
    await tester.pumpAndSettle();
    final editorFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(editorFields.at(0), '7 GB');
    await tester.enterText(editorFields.at(1), '1 H');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('7 GB'));
    await tester.tap(find.text('7 GB'));
    await tester.enterText(find.byType(TextFormField).at(0), '2');
    await tester.enterText(find.byType(TextFormField).at(1), '25000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('PERDANA TELKOMSEL 7 GB - 1 H'), findsOneWidget);
    expect(find.text('Rp50.000'), findsWidgets);
  });

  testWidgets('Perdana can be entered manually without a template', (
    tester,
  ) async {
    await tester.pumpWidget(const BackupIposHglApp());
    await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perdana').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Axis'));
    await tester.tap(find.text('Axis'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Input Manual'));
    await tester.tap(find.text('Input Manual'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '50 GB');
    await tester.enterText(find.byType(TextFormField).at(1), '30 H');
    await tester.enterText(find.byType(TextFormField).at(3), '70000');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('PERDANA AXIS 50 GB - 30 H'), findsOneWidget);
  });

  for (final category in ['LCD', 'Baterai', 'Aksesoris']) {
    testWidgets('$category uses the shared manual product form', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const BackupIposHglApp());
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(category).last);
      await tester.pumpAndSettle();

      expect(find.textContaining('Keterangan Produk'), findsOneWidget);
      expect(find.textContaining('Kode Produk'), findsOneWidget);
      expect(find.text('Provider'), findsNothing);
      expect(find.text('KUOTA'), findsNothing);
      expect(find.text('Subtotal'), findsOneWidget);

      await tester.ensureVisible(find.text('Tambah ke Keranjang'));
      await tester.tap(find.text('Tambah ke Keranjang'));
      await tester.pumpAndSettle();
      expect(find.text('Keterangan produk wajib diisi'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Samsung A12');
      await tester.enterText(find.byType(TextFormField).at(1), 'SKU-01');
      await tester.enterText(find.byType(TextFormField).at(2), '2');
      await tester.enterText(find.byType(TextFormField).at(3), '20000');
      await tester.pumpAndSettle();
      expect(find.text('Rp40.000'), findsWidgets);

      await tester.ensureVisible(find.text('Tambah ke Keranjang'));
      await tester.tap(find.text('Tambah ke Keranjang'));
      await tester.pumpAndSettle();
      expect(find.text('$category • SKU-01'), findsOneWidget);
      expect(find.text('Samsung A12'), findsOneWidget);
      expect(find.textContaining('Keterangan Produk'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(0))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(1))
            .controller!
            .text,
        isEmpty,
      );
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(2))
            .controller!
            .text,
        '1',
      );
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(3))
            .controller!
            .text,
        isEmpty,
      );
    });
  }

  testWidgets('compact template grid supports search, favorite, and show all', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = ProductTemplateStore();
    final quota = TextEditingController();
    final validity = TextEditingController();
    addTearDown(store.dispose);
    addTearDown(quota.dispose);
    addTearDown(validity.dispose);
    for (var i = 1; i <= 12; i++) {
      store.add(
        category: ProductTemplateCategory.voucher,
        provider: 'Telkomsel',
        quota: '$i gb',
        validity: '$i h',
      );
    }
    int? selectedId;
    await tester.pumpWidget(
      _templateSelectorHarness(
        store: store,
        quota: quota,
        validity: validity,
        onSelected: (id) => selectedId = id,
      ),
    );

    expect(find.byType(ProductTemplateTile), findsNWidgets(8));
    expect(
      tester.getTopLeft(find.byType(ProductTemplateTile).at(0)).dy,
      tester.getTopLeft(find.byType(ProductTemplateTile).at(1)).dy,
    );
    expect(
      tester.getTopLeft(find.byType(ProductTemplateTile).at(2)).dy,
      greaterThan(tester.getTopLeft(find.byType(ProductTemplateTile).at(0)).dy),
    );
    expect(find.text('1 GB'), findsOneWidget);
    expect(find.text('1 gb'), findsNothing);
    expect(find.text('12 GB'), findsNothing);

    await tester.ensureVisible(find.text('LIHAT SEMUA'));
    await tester.tap(find.text('LIHAT SEMUA'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductTemplateTile), findsNWidgets(12));
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '12');
    await tester.pumpAndSettle();
    expect(find.byType(ProductTemplateTile), findsOneWidget);
    expect(find.text('12 GB'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah favorit'));
    await tester.pumpAndSettle();
    expect(
      store
          .forProvider(ProductTemplateCategory.voucher, 'Telkomsel')
          .first
          .quota,
      '12 GB',
    );
    expect(find.byTooltip('Hapus favorit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5 h');
    await tester.pumpAndSettle();
    expect(find.byType(ProductTemplateTile), findsOneWidget);
    expect(find.text('5 H'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('TAMPILKAN LEBIH SEDIKIT'));
    await tester.tap(find.text('TAMPILKAN LEBIH SEDIKIT'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductTemplateTile), findsNWidgets(8));
    expect(find.text('12 GB'), findsOneWidget);
    await tester.ensureVisible(find.text('12 GB'));
    await tester.tap(find.text('12 GB'));
    expect(
      selectedId,
      store.forProvider(ProductTemplateCategory.voucher, 'Telkomsel').first.id,
    );
  });

  testWidgets('template grid uses more columns on a tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = ProductTemplateStore();
    final quota = TextEditingController();
    final validity = TextEditingController();
    addTearDown(store.dispose);
    addTearDown(quota.dispose);
    addTearDown(validity.dispose);
    for (var i = 1; i <= 8; i++) {
      store.add(
        category: ProductTemplateCategory.perdana,
        provider: 'Telkomsel',
        quota: '$i GB',
        validity: '1 H',
      );
    }
    await tester.pumpWidget(
      _templateSelectorHarness(
        store: store,
        category: ProductTemplateCategory.perdana,
        quota: quota,
        validity: validity,
        onSelected: (_) {},
      ),
    );
    expect(
      tester.getTopLeft(find.byType(ProductTemplateTile).at(4)).dy,
      tester.getTopLeft(find.byType(ProductTemplateTile).at(0)).dy,
    );
    expect(
      tester.getTopLeft(find.byType(ProductTemplateTile).at(5)).dy,
      greaterThan(tester.getTopLeft(find.byType(ProductTemplateTile).at(0)).dy),
    );
  });

  testWidgets('template search resets when provider or category changes', (
    tester,
  ) async {
    final store = ProductTemplateStore();
    final quota = TextEditingController();
    final validity = TextEditingController();
    addTearDown(store.dispose);
    addTearDown(quota.dispose);
    addTearDown(validity.dispose);
    for (final category in ProductTemplateCategory.values) {
      for (final provider in ['Telkomsel', 'Axis']) {
        for (var i = 1; i <= 9; i++) {
          store.add(
            category: category,
            provider: provider,
            quota: '$i GB',
            validity: '1 H',
          );
        }
      }
    }
    var category = ProductTemplateCategory.voucher;
    var provider = 'Telkomsel';
    late StateSetter updateHarness;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                updateHarness = setState;
                return ProductTemplateSelector(
                  category: category,
                  store: store,
                  provider: provider,
                  templateId: null,
                  isManual: false,
                  quotaController: quota,
                  validityController: validity,
                  onProviderSelected: (value) =>
                      setState(() => provider = value),
                  onTemplateSelected: (_) {},
                  onManualSelected: () {},
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '9');
    await tester.pumpAndSettle();
    expect(find.byType(ProductTemplateTile), findsOneWidget);
    await tester.ensureVisible(find.text('Axis'));
    await tester.tap(find.text('Axis'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(find.byType(ProductTemplateTile), findsNWidgets(8));

    await tester.enterText(find.byType(TextField), '9');
    await tester.pumpAndSettle();
    updateHarness(() => category = ProductTemplateCategory.perdana);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(find.byType(ProductTemplateTile), findsNWidgets(8));
    expect(find.textContaining('Template Perdana'), findsOneWidget);
  });
}

Widget _templateSelectorHarness({
  required ProductTemplateStore store,
  required TextEditingController quota,
  required TextEditingController validity,
  required ValueChanged<int> onSelected,
  ProductTemplateCategory category = ProductTemplateCategory.voucher,
}) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ProductTemplateSelector(
          category: category,
          store: store,
          provider: 'Telkomsel',
          templateId: null,
          isManual: false,
          quotaController: quota,
          validityController: validity,
          onProviderSelected: (_) {},
          onTemplateSelected: onSelected,
          onManualSelected: () {},
        ),
      ),
    ),
  ),
);
