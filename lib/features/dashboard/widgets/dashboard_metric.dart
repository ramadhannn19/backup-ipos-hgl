import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/surface_panel.dart';

class DashboardMetric extends StatelessWidget {
  const DashboardMetric({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
  });

  final String label;
  final IconData icon;
  final Widget value;

  @override
  Widget build(BuildContext context) => SurfacePanel(
    padding: const EdgeInsets.all(17),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: appGreen, size: 22),
        const SizedBox(height: 16),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: appMuted, fontSize: 12),
        ),
        const SizedBox(height: 5),
        value,
      ],
    ),
  );
}
