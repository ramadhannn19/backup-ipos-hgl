import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class SurfacePanel extends StatelessWidget {
  const SurfacePanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: appBorder),
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}
