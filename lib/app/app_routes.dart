import 'package:flutter/material.dart';

import '../core/printer/printer_manager.dart';
import '../features/history/pages/history_page.dart';
import '../features/settings/pages/settings_page.dart';
import '../features/token_pln/pages/token_pln_page.dart';
import '../features/transactions/controllers/transaction_controller.dart';
import '../features/transactions/pages/transaction_page.dart';

enum AppTab { home, history, tokenPln, settings }

extension AppTabRoute on AppTab {
  String get label => switch (this) {
    AppTab.home => 'Beranda',
    AppTab.history => 'Transaksi',
    AppTab.tokenPln => 'Cetak PLN',
    AppTab.settings => 'Pengaturan',
  };

  IconData get icon => switch (this) {
    AppTab.home => Icons.point_of_sale_outlined,
    AppTab.history => Icons.receipt_long_outlined,
    AppTab.tokenPln => Icons.bolt_outlined,
    AppTab.settings => Icons.settings_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppTab.home => Icons.point_of_sale,
    AppTab.history => Icons.receipt_long,
    AppTab.tokenPln => Icons.bolt,
    AppTab.settings => Icons.settings,
  };

  Widget buildPage(
    TransactionController controller,
    PrinterManager printerManager,
    void Function(AppTab) navigate,
  ) => switch (this) {
    AppTab.home => TransactionPage(
      controller: controller,
      printerManager: printerManager,
      onSaved: () => navigate(AppTab.history),
    ),
    AppTab.history => HistoryPage(
      controller: controller,
      printerManager: printerManager,
    ),
    AppTab.tokenPln => TokenPlnPage(printerManager: printerManager),
    AppTab.settings => SettingsPage(printerManager: printerManager),
  };
}
