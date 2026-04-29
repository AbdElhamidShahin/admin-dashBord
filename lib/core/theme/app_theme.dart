import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  🎨 STAYLY DESIGN SYSTEM — Light Premium SaaS Theme
//  Exact colors from README design tokens
// ═══════════════════════════════════════════════════════════════════════════

class AppTheme {
  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const Color background     = Color(0xFFFCFAF8); // warm off-white canvas
  static const Color backgroundAlt  = Color(0xFFF4F1EC); // secondary bg
  static const Color surface        = Color(0xFFF5F3F0); // muted fills
  static const Color card           = Color(0xFFFFFFFF); // white cards
  static const Color sidebarBg      = Color(0xFFFFFFFF);
  static const Color sidebarActive  = Color(0xFFF5F3EF);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFF172126);
  static const Color textSecondary  = Color(0xFF45565E);
  static const Color textMuted      = Color(0xFF606F76);
  static const Color textOnPrimary  = Color(0xFFFCFAF8);

  // ── Brand ─────────────────────────────────────────────────────────────────
  static const Color primary        = Color(0xFF14545D); // deep teal
  static const Color primaryGlow    = Color(0xFF30A69C); // gradient end
  static const Color primaryHover   = Color(0xFF17646E);
  static const Color primaryActive  = Color(0xFF10474F);

  // ── Accent / Status ───────────────────────────────────────────────────────
  static const Color accent         = Color(0xFFF59847); // orange accent
  static const Color success        = Color(0xFF2C9664);
  static const Color warning        = Color(0xFFF59F0A);
  static const Color error          = Color(0xFFDF3A3A);

  // ── Borders ───────────────────────────────────────────────────────────────
  static const Color border         = Color(0xFFE2E7E9);
  static const Color sidebarBorder  = Color(0xFFE7EBED);
  static const Color cardBorder     = Color(0xFFE2E7E9);
  static const Color divider        = Color(0xFFE2E7E9);

  // ── Legacy aliases ────────────────────────────────────────────────────────
  static const Color primaryLight   = Color(0xFF30A69C);
  static const Color primaryDark    = Color(0xFF10474F);
  static const Color sidebarSelected = sidebarActive;

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14545D), Color(0xFF30A69C)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFCFAF8), Color(0xFFF4F1EC)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment(0, -1),
    end: Alignment(0.9, 1),
    colors: [Color(0xFFFFFFFF), Color(0xFFFAF8F5)],
  );

  // ── Shadows ───────────────────────────────────────────────────────────────
  static const List<BoxShadow> shadowXs = [
    BoxShadow(color: Color(0x0A172126), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> shadowSoft = [
    BoxShadow(color: Color(0x0F172126), blurRadius: 8, spreadRadius: -2, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> shadowElegant = [
    BoxShadow(color: Color(0x1A172126), blurRadius: 24, spreadRadius: -8, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> shadowGlow = [
    BoxShadow(color: Color(0x0F14545D), blurRadius: 0, spreadRadius: 1),
    BoxShadow(color: Color(0x5930A69C), blurRadius: 40, spreadRadius: -12, offset: Offset(0, 12)),
  ];

  // ── Radii ─────────────────────────────────────────────────────────────────
  static const double radiusSmall  = 6.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge  = 12.0;
  static const double radiusCard   = 16.0;
  static const double radiusPill   = 999.0;

  // ── Spacing ───────────────────────────────────────────────────────────────
  static const double space4  = 4;
  static const double space6  = 6;
  static const double space8  = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;

  // ── Material ThemeData ────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: primaryGlow,
        surface: card,
        error: error,
        onPrimary: textOnPrimary,
        onSecondary: textOnPrimary,
        onSurface: textPrimary,
        onError: Colors.white,
      ),
      fontFamily: 'Inter',
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF4F1EC).withOpacity(0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: error, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textMuted, fontSize: 14, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: textMuted.withOpacity(0.7), fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        isDense: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: textOnPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusLarge)),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMedium)),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: border),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: textPrimary, fontSize: 20, fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: textMuted),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? primary : Colors.transparent),
        checkColor: MaterialStateProperty.all(textOnPrimary),
        side: const BorderSide(color: border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? textOnPrimary : textMuted),
        trackColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? primary : surface),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimary,
        contentTextStyle: const TextStyle(color: textOnPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusLarge)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Keep darkTheme for backward compat
  static ThemeData get darkTheme => lightTheme;
}
