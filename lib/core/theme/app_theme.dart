import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF1A1A2E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE8EAF6);
  static const Color onPrimaryContainer = Color(0xFF1A1A2E);
  static const Color primaryFixed = Color(0xFFE8EAF6);
  static const Color onPrimaryFixed = Color(0xFF1A1A2E);

  static const Color surfaceTint = Color(0xFF5C6BC0);
  static const Color inversePrimary = Color(0xFFB0BEC5);

  static const Color background = Color(0xFFF5F6FA);
  static const Color surface = Color(0xFFF5F6FA);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF0F2F8);
  static const Color surfaceContainer = Color(0xFFEAECF4);
  static const Color surfaceContainerHigh = Color(0xFFE4E6F0);
  static const Color surfaceContainerHighest = Color(0xFFDEE0EC);
  static const Color surfaceDim = Color(0xFFD8DAE6);
  static const Color surfaceBright = Color(0xFFF5F6FA);

  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color onSurfaceVariant = Color(0xFF49454F);
  static const Color onBackground = Color(0xFF1C1B1F);

  static const Color outline = Color(0xFF79747E);
  static const Color outlineVariant = Color(0xFFCAC4D0);

  static const Color secondary = Color(0xFF5C6BC0);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE8EAF6);
  static const Color onSecondaryContainer = Color(0xFF1A1A2E);
  static const Color secondaryFixed = Color(0xFFE8EAF6);
  static const Color onSecondaryFixed = Color(0xFF1A1A2E);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color accent = Color(0xFF2E7D32);
  static const Color accentContainer = Color(0xFFE8F5E9);

  static ThemeData get lightTheme {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      primaryFixed: primaryFixed,
      onPrimaryFixed: onPrimaryFixed,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceContainerHighest,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainer: surfaceContainer,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainerLowest: surfaceContainerLowest,
      surfaceDim: surfaceDim,
      surfaceBright: surfaceBright,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      inverseSurface: Color(0xFF313033),
      onInverseSurface: Color(0xFFF4EFF4),
      inversePrimary: inversePrimary,
      shadow: Colors.black.withAlpha(18),
      scrim: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'Roboto',

      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: surfaceContainerLowest,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(color: onSurface, fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.5),
      ),

      cardTheme: CardThemeData(elevation: 0, color: surfaceContainerLowest, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), margin: EdgeInsets.zero),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceContainerLowest,
        selectedItemColor: primary,
        unselectedItemColor: onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.3),
        unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.3),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: onPrimary, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: primary, foregroundColor: onPrimary, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      dividerTheme: DividerThemeData(color: outlineVariant, thickness: 0.5, space: 0.5),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primary, circularTrackColor: Color(0xFFE8EAF6)),
      dialogTheme: DialogThemeData(backgroundColor: surfaceContainerLowest, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    );
  }
}
