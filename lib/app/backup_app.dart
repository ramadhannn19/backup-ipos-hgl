import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_shell.dart';

class BackupIposHglApp extends StatelessWidget {
  const BackupIposHglApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Backup IPOS HGL',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const AppShell(),
  );
}
