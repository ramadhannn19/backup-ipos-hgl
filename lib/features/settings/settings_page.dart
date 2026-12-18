import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/page_heading.dart';
import '../../shared/widgets/surface_panel.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Future<String> _appVersion = _loadAppVersion();

  Future<String> _loadAppVersion() async {
    final pubspec = await rootBundle.loadString('pubspec.yaml');
    final version = RegExp(
      r'^version:\s*(.+)$',
      multiLine: true,
    ).firstMatch(pubspec)?.group(1)?.trim();
    return version == null || version.isEmpty ? 'Tidak tersedia' : version;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeading(
              title: 'Pengaturan',
              subtitle: 'Informasi aplikasi kasir cadangan',
            ),
            const SizedBox(height: 24),
            const SurfacePanel(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.print_outlined, color: appPrimary),
                title: Text('Printer Thermal'),
                subtitle: Text('Akan tersedia pada tahap berikutnya'),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Tentang Aplikasi', style: AppTypography.sectionTitle),
            const SizedBox(height: 12),
            SurfacePanel(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.receipt_long_outlined, color: appPrimary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Backup IPOS HGL',
                          style: AppTypography.sectionTitle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dibuat untuk transaksi sementara saat aplikasi IPOS5 JMS sedang mengalami gangguan, sehingga memudahkan pencatatan transaksi.',
                    style: TextStyle(color: appMuted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: appBorder),
                  const SizedBox(height: 14),
                  FutureBuilder<String>(
                    future: _appVersion,
                    builder: (context, snapshot) => _InfoRow(
                      icon: Icons.info_outline_rounded,
                      label: 'Versi aplikasi',
                      value: snapshot.hasError
                          ? 'Tidak tersedia'
                          : snapshot.data ?? 'Memuat...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Developer',
                    value: 'RAMADHAN',
                  ),
                  const SizedBox(height: 12),
                  const _InfoRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'WA',
                    value: '085872870419',
                  ),
                  const SizedBox(height: 12),
                  const _InfoRow(
                    icon: Icons.camera_alt_outlined,
                    label: 'IG',
                    value: '_ramadhann19',
                  ),
                  const SizedBox(height: 12),
                  const _InfoRow(
                    icon: Icons.code_rounded,
                    label: 'GitHub',
                    value: 'github.com/ramadhannn19',
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Made with dedication.\nBuilt for Haurgeulis Cell.\nCopyright © 2026.',
                    style: TextStyle(color: appMuted, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Transaksi di aplikasi ini perlu diinput ulang ke IPOS5 setelah server normal.',
              style: TextStyle(color: appMuted, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: appPrimary),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: appMuted, fontSize: 12)),
            const SizedBox(height: 2),
            SelectableText(
              value,
              style: const TextStyle(
                color: appInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
