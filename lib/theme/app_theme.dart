import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Color palette matching the React app (hsl values converted)
class AppColors {
  // Light mode
  static const backgroundLight = Color(0xFFF8F5F0); // hsl(40,20%,97%)
  static const foregroundLight = Color(0xFF1A1F2E); // hsl(220,20%,14%)
  static const cardLight = Color(0xFFFFFFFF);
  static const primaryLight = Color(0xFF3D9A6A); // hsl(152,45%,42%)
  static const primaryForeground = Color(0xFFFFFFFF);
  static const primarySoftLight = Color(0xFFEBF7F1); // hsl(152,40%,94%)
  static const accentLight = Color(0xFFE8832A); // hsl(28,85%,58%)
  static const accentForeground = Color(0xFFFFFFFF);
  static const accentSoftLight = Color(0xFFFDF0E5);
  static const mutedLight = Color(0xFFEDE9E3); // hsl(40,15%,92%)
  static const mutedForegroundLight = Color(0xFF757A8A); // hsl(220,10%,50%)
  static const borderLight = Color(0xFFE8E3DC); // hsl(40,15%,90%)
  static const destructiveLight = Color(0xFFDC3545); // hsl(0,72%,55%)
  static const successLight = Color(0xFF3D8A6A);

  // Dark mode
  static const backgroundDark = Color(0xFF0D1117); // hsl(220,20%,8%)
  static const foregroundDark = Color(0xFFE8E4DC); // hsl(40,15%,92%)
  static const cardDark = Color(0xFF161B24); // hsl(220,18%,12%)
  static const primaryDark = Color(0xFF4DAB78); // hsl(152,45%,48%)
  static const primarySoftDark = Color(0xFF182B22); // hsl(152,30%,16%)
  static const accentDark = Color(0xFFE07828); // hsl(28,80%,55%)
  static const accentSoftDark = Color(0xFF2B1F10);
  static const mutedDark = Color(0xFF1E2433); // hsl(220,15%,18%)
  static const mutedForegroundDark = Color(0xFF7A8099); // hsl(220,10%,55%)
  static const borderDark = Color(0xFF222A38); // hsl(220,15%,20%)
  static const destructiveDark = Color(0xFFB02A37);
}

ThemeData buildTheme(bool dark) {
  final base = dark ? ThemeData.dark() : ThemeData.light();
  final bg = dark ? AppColors.backgroundDark : AppColors.backgroundLight;
  final fg = dark ? AppColors.foregroundDark : AppColors.foregroundLight;
  final card = dark ? AppColors.cardDark : AppColors.cardLight;
  final primary = dark ? AppColors.primaryDark : AppColors.primaryLight;
  final muted = dark ? AppColors.mutedDark : AppColors.mutedLight;
  final mutedFg = dark
      ? AppColors.mutedForegroundDark
      : AppColors.mutedForegroundLight;
  final border = dark ? AppColors.borderDark : AppColors.borderLight;

  return base.copyWith(
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: primary,
      onPrimary: AppColors.primaryForeground,
      secondary: AppColors.accentLight,
      onSecondary: AppColors.accentForeground,
      error: dark ? AppColors.destructiveDark : AppColors.destructiveLight,
      onError: Colors.white,
      surface: card,
      onSurface: fg,
    ),
    cardColor: card,
    dividerColor: border,
    textTheme: GoogleFonts.plusJakartaSansTextTheme(
      base.textTheme,
    ).apply(bodyColor: fg, displayColor: fg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary.withValues(alpha: 0.4), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: TextStyle(color: mutedFg, fontSize: 14),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: card.withValues(alpha: 0.9),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        color: fg,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: fg),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: card,
      selectedItemColor: primary,
      unselectedItemColor: mutedFg,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
    ),
  );
}

// Extension to make colors accessible easily
extension ContextColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
  Color get fg => isDark ? AppColors.foregroundDark : AppColors.foregroundLight;
  Color get cardColor => isDark ? AppColors.cardDark : AppColors.cardLight;
  Color get primary => isDark ? AppColors.primaryDark : AppColors.primaryLight;
  Color get accent => isDark ? AppColors.accentDark : AppColors.accentLight;
  Color get muted => isDark ? AppColors.mutedDark : AppColors.mutedLight;
  Color get mutedFg =>
      isDark ? AppColors.mutedForegroundDark : AppColors.mutedForegroundLight;
  Color get borderColor =>
      isDark ? AppColors.borderDark : AppColors.borderLight;
  Color get destructive =>
      isDark ? AppColors.destructiveDark : AppColors.destructiveLight;
  Color get primarySoft =>
      isDark ? AppColors.primarySoftDark : AppColors.primarySoftLight;
  Color get accentSoft =>
      isDark ? AppColors.accentSoftDark : AppColors.accentSoftLight;
}

// Gradient helpers
LinearGradient gradientPrimary(bool dark) => LinearGradient(
  colors: dark
      ? [AppColors.primaryDark, const Color(0xFF5DC48A)]
      : [AppColors.primaryLight, const Color(0xFF52BF80)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

LinearGradient gradientAccent(bool dark) => LinearGradient(
  colors: dark
      ? [AppColors.accentDark, const Color(0xFFEA9A50)]
      : [AppColors.accentLight, const Color(0xFFEE9844)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
