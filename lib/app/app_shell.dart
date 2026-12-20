import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/printer/printer_manager.dart';
import '../features/transactions/controllers/transaction_controller.dart';
import '../features/transactions/data/transaction_repository.dart';
import 'app_routes.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final TransactionController _controller = TransactionController();
  final PrinterManager _printerManager = PrinterManager();
  AppTab _selected = AppTab.home;
  bool _exitDialogOpen = false;
  TransactionRepository? _repository;
  bool _ready = false;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      if (Platform.isAndroid) {
        final repository = await TransactionRepository.open();
        if (!mounted) {
          repository.close();
          return;
        }
        _repository = repository;
        _controller.loadFrom(repository);
      }
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _printerManager.dispose();
    _repository?.close();
    super.dispose();
  }

  void _goTo(AppTab tab) => setState(() => _selected = tab);

  Future<void> _confirmExit() async {
    if (_exitDialogOpen) return;
    _exitDialogOpen = true;
    try {
      final shouldExit = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Keluar Aplikasi?'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari Backup IPOS HGL?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        ),
      );
      if (shouldExit == true && mounted) await SystemNavigator.pop();
    } finally {
      _exitDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Scaffold(
        body: Center(
          child: _loadError == null
              ? const CircularProgressIndicator()
              : Text('Gagal membuka data lokal: $_loadError'),
        ),
      );
    }
    final tablet = MediaQuery.sizeOf(context).width >= 800;
    return PopScope<void>(
      canPop: _selected != AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selected == AppTab.home) _confirmExit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              if (tablet)
                NavigationRail(
                  selectedIndex: _selected.index,
                  onDestinationSelected: (index) => _goTo(AppTab.values[index]),
                  labelType: NavigationRailLabelType.all,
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
                        tab.buildPage(_controller, _printerManager, _goTo),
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
                      label: tab.label,
                    ),
                ],
              ),
      ),
    );
  }
}
