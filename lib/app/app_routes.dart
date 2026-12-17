import 'package:flutter/material.dart';

import '../features/history/history_page.dart';
import '../features/settings/settings_page.dart';
import '../features/transactions/transaction_controller.dart';
import '../features/transactions/transaction_page.dart';

enum AppTab { home, history, settings }

extension AppTabRoute on AppTab {
  String get label => switch (this) {
    AppTab.home => 'Beranda',
    AppTab.history => 'Riwayat',
    AppTab.settings => 'Pengaturan',
  };

  IconData get icon => switch (this) {
    AppTab.home => Icons.point_of_sale_outlined,
    AppTab.history => Icons.receipt_long_outlined,
    AppTab.settings => Icons.settings_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppTab.home => Icons.point_of_sale,
    AppTab.history => Icons.receipt_long,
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
    AppTab.settings => const SettingsPage(),
  };
}
