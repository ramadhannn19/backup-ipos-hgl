import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../models/cart_item.dart';
import '../models/product_template.dart';
import '../models/sale.dart';

class TransactionRepository {
  TransactionRepository._(this._db);

  final Database _db;

  static Future<TransactionRepository> open() async {
    final directory = await getApplicationSupportDirectory();
    return openAt(
      '${directory.path}${Platform.pathSeparator}backup_ipos_hgl.db',
    );
  }

  static TransactionRepository openAt(String path) {
    final db = sqlite3.open(path);
    final version =
        db.select('PRAGMA user_version').first['user_version'] as int;
    if (version > 1) {
      db.dispose();
      throw StateError('Versi database belum didukung: $version');
    }
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id TEXT PRIMARY KEY,
        created_at INTEGER NOT NULL,
        customer TEXT NOT NULL,
        customer_type TEXT NOT NULL,
        confirmed_by TEXT
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        sale_id TEXT NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        code TEXT NOT NULL,
        unit_price INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        PRIMARY KEY (sale_id, position)
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS product_templates (
        id INTEGER PRIMARY KEY,
        category TEXT NOT NULL,
        provider TEXT NOT NULL,
        quota TEXT NOT NULL,
        validity TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS draft_items (
        position INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        code TEXT NOT NULL,
        unit_price INTEGER NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS draft_customer (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        customer_type TEXT NOT NULL,
        customer_name TEXT NOT NULL
      )
    ''');
    db.execute('PRAGMA user_version = 1');
    return TransactionRepository._(db);
  }

  void close() => _db.dispose();

  T _atomic<T>(T Function() action) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final result = action();
      _db.execute('COMMIT');
      return result;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  List<Sale> loadSales() => [
    for (final row in _db.select(
      'SELECT * FROM sales ORDER BY created_at DESC, id DESC',
    ))
      Sale(
        id: row['id'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created_at'] as int,
        ),
        customer: row['customer'] as String,
        customerType: CustomerType.values.byName(
          row['customer_type'] as String,
        ),
        items: [
          for (final item in _db.select(
            'SELECT * FROM sale_items WHERE sale_id = ? ORDER BY position',
            [row['id']],
          ))
            _item(item),
        ],
      ),
  ];

  Map<String, IposEmployee> loadConfirmations() => {
    for (final row in _db.select(
      'SELECT id, confirmed_by FROM sales WHERE confirmed_by IS NOT NULL',
    ))
      row['id'] as String: IposEmployee.values.byName(
        row['confirmed_by'] as String,
      ),
  };

  List<CartItem> loadDraftItems() => [
    for (final row in _db.select('SELECT * FROM draft_items ORDER BY position'))
      _item(row),
  ];

  (CustomerType, String) loadDraftCustomer() {
    final rows = _db.select(
      'SELECT customer_type, customer_name FROM draft_customer WHERE id = 1',
    );
    if (rows.isEmpty) return (CustomerType.grosir, '');
    return (
      CustomerType.values.byName(rows.first['customer_type'] as String),
      rows.first['customer_name'] as String,
    );
  }

  static CartItem _item(Row row) => CartItem(
    name: row['name'] as String,
    category: row['category'] as String,
    code: row['code'] as String,
    unitPrice: row['unit_price'] as int,
    quantity: row['quantity'] as int,
  );

  void saveDraft(List<CartItem> cart, CustomerType type, String name) =>
      _atomic(() {
        _db.execute('DELETE FROM draft_items');
        for (var i = 0; i < cart.length; i++) {
          final item = cart[i];
          _db.execute('INSERT INTO draft_items VALUES (?, ?, ?, ?, ?, ?)', [
            i,
            item.name,
            item.category,
            item.code,
            item.unitPrice,
            item.quantity,
          ]);
        }
        _db.execute('INSERT OR REPLACE INTO draft_customer VALUES (1, ?, ?)', [
          type.name,
          name,
        ]);
      });

  void saveDraftCustomer(CustomerType type, String name) => _db.execute(
    'INSERT OR REPLACE INTO draft_customer VALUES (1, ?, ?)',
    [type.name, name],
  );

  void saveSale(Sale sale) => _atomic(() {
    _db.execute(
      'INSERT INTO sales (id, created_at, customer, customer_type) VALUES (?, ?, ?, ?)',
      [
        sale.id,
        sale.createdAt.millisecondsSinceEpoch,
        sale.customer,
        sale.customerType.name,
      ],
    );
    for (var i = 0; i < sale.items.length; i++) {
      final item = sale.items[i];
      _db.execute('INSERT INTO sale_items VALUES (?, ?, ?, ?, ?, ?, ?)', [
        sale.id,
        i,
        item.name,
        item.category,
        item.code,
        item.unitPrice,
        item.quantity,
      ]);
    }
    _db.execute('DELETE FROM draft_items');
    _db.execute('DELETE FROM draft_customer');
  });

  bool confirmIpos5(String id, IposEmployee employee) {
    _db.execute(
      'UPDATE sales SET confirmed_by = ? WHERE id = ? AND confirmed_by IS NULL',
      [employee.name, id],
    );
    return _db.updatedRows > 0;
  }

  bool deleteSale(String id) {
    _db.execute('DELETE FROM sales WHERE id = ? AND confirmed_by IS NULL', [
      id,
    ]);
    return _db.updatedRows > 0;
  }

  List<ProductTemplate> loadTemplates() => [
    for (final row in _db.select('SELECT * FROM product_templates ORDER BY id'))
      ProductTemplate(
        id: row['id'] as int,
        category: ProductTemplateCategory.values.byName(
          row['category'] as String,
        ),
        provider: row['provider'] as String,
        quota: row['quota'] as String,
        validity: row['validity'] as String,
        isFavorite: row['is_favorite'] == 1,
      ),
  ];

  void saveTemplate(ProductTemplate template) => _db.execute(
    'INSERT OR REPLACE INTO product_templates VALUES (?, ?, ?, ?, ?, ?)',
    [
      template.id,
      template.category.name,
      template.provider,
      template.quota,
      template.validity,
      template.isFavorite ? 1 : 0,
    ],
  );

  void deleteTemplate(int id) =>
      _db.execute('DELETE FROM product_templates WHERE id = ?', [id]);
}
