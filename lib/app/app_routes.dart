import 'package:flutter/material.dart';

import '../features/history/history_page.dart';
import '../features/settings/settings_page.dart';
import '../features/token_pln/token_pln_page.dart';
import '../features/transactions/transaction_controller.dart';
import '../features/transactions/transaction_page.dart';

enum AppTab { home, history, tokenPln, settings }

extension AppTabRoute on AppTab {
  String get label => switch (this) {
    AppTab.home => 'Beranda',
    AppTab.history => 'Riwayat',
    AppTab.tokenPln => 'Cetak Token PLN',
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
    void Function(AppTab) navigate,
  ) => switch (this) {
    AppTab.home => TransactionPage(
      controller: controller,
      onSaved: () => navigate(AppTab.history),
    ),
    AppTab.history => HistoryPage(controller: controller),
    AppTab.tokenPln => const TokenPlnPage(),
    AppTab.settings => const SettingsPage(),
  };
}
