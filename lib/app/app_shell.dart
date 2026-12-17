import 'package:flutter/material.dart';

import '../features/transactions/transaction_controller.dart';
import 'app_routes.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final TransactionController _controller = TransactionController();
  AppTab _selected = AppTab.dashboard;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(AppTab tab) => setState(() => _selected = tab);

  @override
  Widget build(BuildContext context) {
    final tablet = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (tablet)
              NavigationRail(
                selectedIndex: _selected.index,
                onDestinationSelected: (index) => _goTo(AppTab.values[index]),
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.white,
                destinations: [
                  for (final tab in AppTab.values)
                    NavigationRailDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selectedIcon),
                      label: Text(tab.label),
                    ),
                ],
              ),
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => IndexedStack(
                  index: _selected.index,
                  children: [
                    for (final tab in AppTab.values)
                      tab.buildPage(_controller, _goTo),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: tablet
          ? null
          : NavigationBar(
              selectedIndex: _selected.index,
              onDestinationSelected: (index) => _goTo(AppTab.values[index]),
              height: 72,
              destinations: [
                for (final tab in AppTab.values)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.phoneLabel,
                  ),
              ],
            ),
    );
  }
}
