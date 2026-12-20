import 'package:flutter/material.dart';

import '../../../core/printer/printer_manager.dart';
import '../../../core/printer/printer_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/surface_panel.dart';

class PrinterSettingsPanel extends StatefulWidget {
  const PrinterSettingsPanel({super.key, required this.manager});

  final PrinterManager manager;

  @override
  State<PrinterSettingsPanel> createState() => _PrinterSettingsPanelState();
}

class _PrinterSettingsPanelState extends State<PrinterSettingsPanel> {
  bool _working = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.manager,
    builder: (context, _) {
      final manager = widget.manager;
      final status = switch (manager.status) {
        PrinterStatus.connected =>
          'Terhubung: ${manager.device?.name ?? 'Printer'}',
        PrinterStatus.connecting => 'Menghubungkan printer...',
        PrinterStatus.disconnected => 'Belum terhubung',
      };
      return SurfacePanel(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.print_outlined,
                  color: manager.status == PrinterStatus.connected
                      ? appPrimary
                      : appMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Printer Thermal',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(status, style: const TextStyle(color: appMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Pasangkan printer di Bluetooth Android, lalu pilih perangkat di bawah.',
              style: TextStyle(color: appMuted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _working
                      ? null
                      : () => _run(manager.refreshDevices),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Muat perangkat'),
                ),
                if (manager.status == PrinterStatus.connected)
                  TextButton(
                    onPressed: _working ? null : () => _run(manager.disconnect),
                    child: const Text('Putuskan'),
                  )
                else if (manager.device != null)
                  TextButton(
                    onPressed: _working ? null : () => _run(manager.reconnect),
                    child: const Text('Hubungkan ulang'),
                  ),
              ],
            ),
            for (final device in manager.pairedDevices)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bluetooth_rounded, color: appPrimary),
                title: Text(device.name),
                subtitle: Text(device.address),
                trailing:
                    manager.status == PrinterStatus.connected &&
                        manager.device?.address == device.address
                    ? const Icon(Icons.check_circle, color: appPrimary)
                    : const Icon(Icons.chevron_right),
                onTap: _working
                    ? null
                    : () => _run(() => manager.connect(device)),
              ),
          ],
        ),
      );
    },
  );
}
