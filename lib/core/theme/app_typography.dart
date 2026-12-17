import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const textTheme = TextTheme(bodyMedium: TextStyle(color: appInk));
  static const sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: appInk,
  );
  static const metricValue = TextStyle(
    color: appInk,
    fontWeight: FontWeight.w800,
    fontSize: 24,
  );
}
