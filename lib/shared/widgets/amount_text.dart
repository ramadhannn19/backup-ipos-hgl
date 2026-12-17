import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme/app_colors.dart';

class AmountText extends StatelessWidget {
  const AmountText(this.amount, {super.key, this.large = false});

  final int amount;
  final bool large;

  @override
  Widget build(BuildContext context) => Text(
    rupiah(amount),
    style: TextStyle(
      color: appInk,
      fontWeight: FontWeight.w800,
      fontSize: large ? 24 : 16,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}
