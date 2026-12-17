import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const textTheme = TextTheme(bodyMedium: TextStyle(color: appInk));
  static const sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: appInk,
  );
  static const fieldLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: appInk,
  );
  static const inputValue = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: appInk,
  );
}
