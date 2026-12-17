import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/page_heading.dart';
import '../../shared/widgets/surface_panel.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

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
            SurfacePanel(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: const Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.wifi_off_outlined, color: appGreen),
                    title: Text('Mode operasi'),
                    subtitle: Text('Offline · tanpa koneksi server'),
                  ),
                  Divider(height: 1, color: appBorder),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.storage_outlined, color: appGreen),
                    title: Text('Penyimpanan'),
                    subtitle: Text('Sementara selama aplikasi terbuka'),
                  ),
                  Divider(height: 1, color: appBorder),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.print_outlined, color: appGreen),
                    title: Text('Printer thermal'),
                    subtitle: Text('Akan tersedia pada tahap berikutnya'),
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
