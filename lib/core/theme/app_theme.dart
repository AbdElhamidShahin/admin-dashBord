import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  🎨 STAYLY DESIGN SYSTEM - COMPLETE THEME
// ═══════════════════════════════════════════════════════════════════════════

class AppTheme {
  // Primary Colors - Stayly Dark Theme
  static const Color bg_dark = Color(0xFF0F1117);       // Main background
  static const Color bg_card = Color(0xFF161B27);       // Card surface
  static const Color bg_hover = Color(0xFF1C2333);      // Hover state
  static const Color bg_input = Color(0xFF252731);      // Input background
  static const Color border_dark = Color(0xFF262626);   // Border color
  static const Color border_light = Color(0xFF404040);  // Light border

  // Text Colors
  static const Color text_primary = Color(0xFFFFFFFF);    // White
  static const Color text_secondary = Color(0xFFA1A1AA);  // Gray
  static const Color text_muted = Color(0xFF71717A);      // Dark gray

  // Accent Colors (Stayly Purple)
  static const Color accent_primary = Color(0xFF7C3AED);  // Purple
  static const Color accent_success = Color(0xFF10B981);  // Green
  static const Color accent_warning = Color(0xFFF59E0B);  // Amber
  static const Color accent_danger = Color(0xFFEF4444);   // Red
  static const Color accent_info = Color(0xFF3B82F6);     // Blue
  static const Color accent_orange = Color(0xFFF97316);   // Orange

  // Legacy aliases (for backwards compatibility)
  static const Color primary = accent_primary;
  static const Color primaryLight = accent_info;
  static const Color primaryDark = Color(0xFF6D28D9);
  static const Color accent = accent_success;
  static const Color warning = accent_warning;
  static const Color error = accent_danger;
  static const Color surface = bg_input;
  static const Color background = bg_dark;
  static const Color card = bg_card;
  static const Color cardBorder = border_dark;
  static const Color textPrimary = text_primary;
  static const Color textSecondary = text_secondary;
  static const Color textMuted = text_muted;
  static const Color sidebarBg = bg_dark;
  static const Color sidebarSelected = bg_hover;
  static const Color divider = border_dark;

  // ═══════════════════════════════════════════════════════════════════════════
  //  📏 SPACING SCALE
  // ═══════════════════════════════════════════════════════════════════════════
  
  static const double spacing_xs = 4;
  static const double spacing_sm = 8;
  static const double spacing_md = 12;
  static const double spacing_lg = 16;
  static const double spacing_xl = 20;
  static const double spacing_2xl = 24;
  static const double spacing_3xl = 32;

  // ═══════════════════════════════════════════════════════════════════════════
  //  🔲 BORDER RADIUS
  // ═══════════════════════════════════════════════════════════════════════════

  static const double radius_sm = 8;
  static const double radius_md = 10;
  static const double radius_lg = 12;
  static const double radius_xl = 14;
  static const double radius_2xl = 16;
  static const double radius_pill = 20;

  // ═══════════════════════════════════════════════════════════════════════════
  //  ✨ SHADOWS
  // ═══════════════════════════════════════════════════════════════════════════

  static const List<BoxShadow> shadow_sm = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> shadow_md = [
    BoxShadow(
      color: Color(0x19000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadow_lg = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg_dark,
      colorScheme: const ColorScheme.dark(
        primary: accent_primary,
        secondary: accent_success,
        surface: bg_card,
        background: bg_dark,
        error: accent_danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: text_primary,
        onBackground: text_primary,
        onError: Colors.white,
      ),
      fontFamily: 'Inter',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: text_primary,
          height: 1.2,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: text_primary,
          height: 1.3,
        ),
        displaySmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: text_primary,
          height: 1.4,
        ),
        headlineLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: text_primary,
          height: 1.4,
        ),
        headlineMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: text_primary,
          height: 1.4,
        ),
        headlineSmall: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: text_primary,
          height: 1.5,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: text_primary,
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: text_primary,
        ),
        titleSmall: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: text_secondary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: text_primary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: text_secondary,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: text_muted,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: text_primary,
          letterSpacing: 0.5,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text_secondary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: text_muted,
          letterSpacing: 0.8,
        ),
      ),
      // cardTheme: CardTheme(
      //   color: bg_card,
      //   elevation: 0,
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.circular(radius_xl),
      //     side: const BorderSide(color: border_dark),
      //   ),
      //   margin: EdgeInsets.zero,
      // ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bg_input,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius_md),
          borderSide: const BorderSide(color: border_dark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius_md),
          borderSide: const BorderSide(color: border_dark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius_md),
          borderSide: const BorderSide(color: accent_primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius_md),
          borderSide: const BorderSide(color: accent_danger),
        ),
        labelStyle: const TextStyle(color: text_secondary, fontSize: 14),
        hintStyle: const TextStyle(color: text_muted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent_primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius_md)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text_primary,
          side: const BorderSide(color: border_dark),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius_md)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border_dark, thickness: 1),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg_dark,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: text_primary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: text_secondary),
        centerTitle: false,
      ),
    );
  }
}
