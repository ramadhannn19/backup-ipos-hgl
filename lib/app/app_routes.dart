import 'package:flutter/material.dart';

import '../features/dashboard/dashboard_page.dart';
import '../features/history/history_page.dart';
import '../features/settings/settings_page.dart';
import '../features/transactions/transaction_controller.dart';
import '../features/transactions/transaction_page.dart';

enum AppTab { dashboard, transaction, history, settings }

extension AppTabRoute on AppTab {
  String get label => switch (this) {
    AppTab.dashboard => 'Dashboard',
    AppTab.transaction => 'Transaksi',
    AppTab.history => 'Riwayat',
    AppTab.settings => 'Pengaturan',
  };

  String get phoneLabel => this == AppTab.dashboard ? 'Beranda' : label;

  IconData get icon => switch (this) {
    AppTab.dashboard => Icons.dashboard_outlined,
    AppTab.transaction => Icons.add_shopping_cart_outlined,
    AppTab.history => Icons.receipt_long_outlined,
    AppTab.settings => Icons.settings_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppTab.dashboard => Icons.dashboard,
    AppTab.transaction => Icons.add_shopping_cart,
    AppTab.history => Icons.receipt_long,
    AppTab.settings => Icons.settings,
  };

  Widget buildPage(
    TransactionController controller,
    void Function(AppTab) navigate,
  ) => switch (this) {
    AppTab.dashboard => DashboardPage(
      controller: controller,
      onNewSale: () => navigate(AppTab.transaction),
      onHistory: () => navigate(AppTab.history),
    ),
    AppTab.transaction => TransactionPage(
      controller: controller,
      onSaved: () => navigate(AppTab.history),
    ),
    AppTab.history => HistoryPage(controller: controller),
    AppTab.settings => const SettingsPage(),
  };
}
