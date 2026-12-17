import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: appBackground,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: appPrimary,
          surface: appSurface,
        ).copyWith(
          primary: appPrimary,
          onPrimary: appSurface,
          primaryContainer: appPrimarySoft,
          onPrimaryContainer: appPrimary,
          secondary: appPrimary,
          onSecondary: appSurface,
          secondaryContainer: appPrimarySoft,
          onSecondaryContainer: appPrimary,
          tertiary: appPrimary,
          onTertiary: appSurface,
          tertiaryContainer: appPrimarySoft,
          onTertiaryContainer: appPrimary,
          surface: appSurface,
          onSurface: appInk,
          onSurfaceVariant: appMuted,
          outline: appBorder,
          inverseSurface: appInk,
          onInverseSurface: appSurface,
        ),
    textTheme: AppTypography.textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: appBackground,
      foregroundColor: appInk,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: appSurface,
      indicatorColor: appPrimarySoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? appPrimary : appMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected) ? appPrimary : appMuted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w400,
        ),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: appSurface,
      indicatorColor: appPrimarySoft,
      selectedIconTheme: IconThemeData(color: appPrimary),
      unselectedIconTheme: IconThemeData(color: appMuted),
      selectedLabelTextStyle: TextStyle(
        color: appPrimary,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: TextStyle(color: appMuted),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? appPrimarySoft
              : appSurface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? appPrimary : appInk,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: appSurface,
      hintStyle: const TextStyle(color: appMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: appInputBorder, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: appInputBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: appPrimary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: appPrimary,
        foregroundColor: appSurface,
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
