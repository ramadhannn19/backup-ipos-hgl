import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel({
    super.key,
    required this.label,
    this.isRequired = false,
    this.isOptional = false,
  });

  final String label;
  final bool isRequired;
  final bool isOptional;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: AppTypography.fieldLabel,
      children: [
        TextSpan(text: label),
        if (isRequired)
          const TextSpan(
            text: ' *',
            style: TextStyle(color: appPrimary, fontWeight: FontWeight.w800),
          ),
        if (isOptional)
          const TextSpan(
            text: '  Opsional',
            style: TextStyle(color: appMuted, fontSize: 11),
          ),
      ],
    ),
  );
}
