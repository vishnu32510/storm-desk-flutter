import 'package:code_store_theme/code_store_theme.dart';
import 'package:flutter/material.dart';

/// Exact Storm Desk web color palette (Tailwind Slate + Blue 600 + hazard pins).
class StormDeskColors {
  StormDeskColors._();

  // Brand & Surfaces (Light — matches web default)
  static const Color primaryLight = Color(0xFF2563EB); // blue-600
  static const Color primaryDark = Color(0xFF3B82F6); // blue-500
  static const Color scaffoldLight = Color(0xFFF8FAFC); // slate-50
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0); // slate-200
  static const Color textPrimaryLight = Color(0xFF0F172A); // slate-900
  static const Color textSecondaryLight = Color(0xFF64748B); // slate-500
  static const Color chipBgLight = Color(0xFFF1F5F9); // slate-100

  // Brand & Surfaces (Dark)
  static const Color scaffoldDark = Color(0xFF020617); // slate-950
  static const Color surfaceDark = Color(0xFF0F172A); // slate-900
  static const Color borderDark = Color(0xFF1E293B); // slate-800
  static const Color textPrimaryDark = Color(0xFFF8FAFC); // slate-50
  static const Color textSecondaryDark = Color(0xFF94A3B8); // slate-400
  static const Color chipBgDark = Color(0xFF1E293B); // slate-800

  // Highlight & Status
  static const Color quoteHighlightBg = Color(0xFFFEF08A); // yellow-200
  static const Color quoteHighlightText = Color(0xFF0F172A);
  static const Color statusGreen = Color(0xFF16A34A); // green-600
  static const Color statusAmber = Color(0xFFD97706); // amber-600
  static const Color statusRed = Color(0xFFDC2626); // red-600

  /// Hazard pin & badge color (1:1 parity with web `frontend/src/utils/format.ts`).
  static Color eventColor(String? eventType) {
    if (eventType == null || eventType.trim().isEmpty) {
      return const Color(0xFF64748B); // slate
    }
    final t = eventType.toLowerCase();
    if (t.contains('tornado')) return const Color(0xFFDC2626); // red
    if (t.contains('hail')) return const Color(0xFF7C3AED); // violet
    if (t.contains('flood') || t.contains('rain')) {
      return const Color(0xFF2563EB); // blue
    }
    if (t.contains('wildfire') || t.contains('heat') || t.contains('drought')) {
      return const Color(0xFFEA580C); // orange
    }
    if (t.contains('wind') || t.contains('dust')) {
      return const Color(0xFFD97706); // amber
    }
    if (t.contains('snow') ||
        t.contains('winter') ||
        t.contains('ice') ||
        t.contains('blizzard') ||
        t.contains('cold')) {
      return const Color(0xFF0891B2); // cyan
    }
    return const Color(0xFF475569);
  }
}

class StormDeskTheme {
  StormDeskTheme._();

  static AppThemeConfig get light => AppThemeConfig(
    id: 'storm_light',
    name: 'Storm Light',
    icon: Icons.wb_sunny_rounded,
    themeMode: ThemeMode.light,
    themeData: ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: StormDeskColors.scaffoldLight,
      colorScheme: const ColorScheme.light(
        primary: StormDeskColors.primaryLight,
        onPrimary: Colors.white,
        secondary: Color(0xFF475569),
        onSecondary: Colors.white,
        surface: StormDeskColors.surfaceLight,
        onSurface: StormDeskColors.textPrimaryLight,
        onSurfaceVariant: StormDeskColors.textSecondaryLight,
        surfaceContainerHighest: StormDeskColors.chipBgLight,
        outline: StormDeskColors.borderLight,
        outlineVariant: StormDeskColors.borderLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: StormDeskColors.surfaceLight,
        foregroundColor: StormDeskColors.textPrimaryLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: StormDeskColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: StormDeskColors.borderLight),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: StormDeskColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StormDeskColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StormDeskColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: StormDeskColors.primaryLight,
            width: 1.6,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: StormDeskColors.surfaceLight,
        indicatorColor: StormDeskColors.primaryLight.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? StormDeskColors.primaryLight
                : StormDeskColors.textSecondaryLight,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? StormDeskColors.primaryLight
                : StormDeskColors.textSecondaryLight,
          );
        }),
      ),
    ),
  );

  static AppThemeConfig get dark => AppThemeConfig(
    id: 'storm_dark',
    name: 'Storm Dark',
    icon: Icons.nightlight_round,
    themeMode: ThemeMode.dark,
    themeData: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: StormDeskColors.scaffoldDark,
      colorScheme: const ColorScheme.dark(
        primary: StormDeskColors.primaryDark,
        onPrimary: Colors.white,
        secondary: Color(0xFF94A3B8),
        onSecondary: StormDeskColors.scaffoldDark,
        surface: StormDeskColors.surfaceDark,
        onSurface: StormDeskColors.textPrimaryDark,
        onSurfaceVariant: StormDeskColors.textSecondaryDark,
        surfaceContainerHighest: StormDeskColors.chipBgDark,
        outline: StormDeskColors.borderDark,
        outlineVariant: StormDeskColors.borderDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: StormDeskColors.surfaceDark,
        foregroundColor: StormDeskColors.textPrimaryDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: StormDeskColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: StormDeskColors.borderDark),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: StormDeskColors.surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StormDeskColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StormDeskColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: StormDeskColors.primaryDark,
            width: 1.6,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: StormDeskColors.surfaceDark,
        indicatorColor: StormDeskColors.primaryDark.withValues(alpha: 0.2),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? StormDeskColors.primaryDark
                : StormDeskColors.textSecondaryDark,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? StormDeskColors.primaryDark
                : StormDeskColors.textSecondaryDark,
          );
        }),
      ),
    ),
  );

  static AppThemeConfig get system => AppThemeConfig(
    id: 'storm_system',
    name: 'System',
    icon: Icons.brightness_auto_rounded,
    themeMode: ThemeMode.system,
    themeData: light.themeData,
  );

  static List<AppThemeConfig> get themes => [light, dark, system];
}
