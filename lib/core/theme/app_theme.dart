import 'package:flutter/material.dart';

import '../../models/day_status.dart';

class AppTheme {
  const AppTheme._();

  static const Color primary = Color(0xFF7B61FF);
  static const Color secondary = Color(0xFF4A80F0);
  static const Color background = Color(0xFFF7F9FC);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6D7385);
  static const Color softOrange = Color(0xFFFFE6C7);
  static const Color softPurple = Color(0xFFE6DEFF);
  static const Color softNightBlue = Color(0xFFD8E4FF);
  static const Color softRecoveryBlue = Color(0xFFDDF4FF);
  static const Color softGreen = Color(0xFFDDF8EA);
  static const Color border = Color(0xFFE9EDF5);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> get softShadow => const [
        BoxShadow(
          color: Color(0x120E1733),
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ];

  static Color statusColor(DayStatus status) {
    switch (status) {
      case DayStatus.day:
        return softOrange;
      case DayStatus.night:
        return softNightBlue;
      case DayStatus.recovery:
        return softRecoveryBlue;
      case DayStatus.off:
        return softGreen;
    }
  }

  static Color statusAccent(DayStatus status) {
    switch (status) {
      case DayStatus.day:
        return const Color(0xFFF2994A);
      case DayStatus.night:
        return const Color(0xFF264A9B);
      case DayStatus.recovery:
        return const Color(0xFF3FA9F5);
      case DayStatus.off:
        return const Color(0xFF2DBE7F);
    }
  }

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      surface: Colors.white,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.45,
          color: textSecondary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: textSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: CircleBorder(),
      ),
    );
  }
}
