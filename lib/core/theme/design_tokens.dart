import 'package:flutter/material.dart';
import 'app_theme.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  📐 DESIGN TOKENS - Reusable styling constants
// ═══════════════════════════════════════════════════════════════════════════

class UITokens {
  // Colors
  static const primaryColor = AppTheme.accent_primary;
  static const successColor = AppTheme.accent_success;
  static const warningColor = AppTheme.accent_warning;
  static const dangerColor = AppTheme.accent_danger;
  static const infoColor = AppTheme.accent_info;
  static const orangeColor = AppTheme.accent_orange;

  // Spacing
  static const xs = AppTheme.spacing_xs;
  static const sm = AppTheme.spacing_sm;
  static const md = AppTheme.spacing_md;
  static const lg = AppTheme.spacing_lg;
  static const xl = AppTheme.spacing_xl;
  static const xxl = AppTheme.spacing_2xl;
  static const xxxl = AppTheme.spacing_3xl;

  // Border Radius
  static const radiusSm = AppTheme.radius_sm;
  static const radiusMd = AppTheme.radius_md;
  static const radiusLg = AppTheme.radius_lg;
  static const radiusXl = AppTheme.radius_xl;
  static const radiusXxl = AppTheme.radius_2xl;
  static const radiusPill = AppTheme.radius_pill;

  // Shadows
  static const shadowSm = AppTheme.shadow_sm;
  static const shadowMd = AppTheme.shadow_md;
  static const shadowLg = AppTheme.shadow_lg;

  // Card styling
  static final cardDecoration = BoxDecoration(
    color: AppTheme.bg_card,
    borderRadius: BorderRadius.circular(radiusXl),
    border: Border.all(color: AppTheme.border_dark),
  );

  static final cardDecorationWithHover = BoxDecoration(
    color: AppTheme.bg_card,
    borderRadius: BorderRadius.circular(radiusXl),
    border: Border.all(color: AppTheme.border_dark),
    boxShadow: shadowMd,
  );

  // Button styling
  static final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radiusMd),
  );

  static final buttonPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: sm,
  );

  // Table styling
  static const tableHeaderHeight = 44.0;
  static const tableRowHeight = 50.0;
  static const tableHeaderPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);
  static const tableRowPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);

  // Input styling
  static final inputDecoration = InputDecoration(
    filled: true,
    fillColor: AppTheme.bg_input,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMd),
      borderSide: const BorderSide(color: AppTheme.border_dark),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: lg, vertical: md),
  );

  // Badge styling
  static final badgeShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radiusPill),
  );

  static const badgePadding = EdgeInsets.symmetric(horizontal: md, vertical: xs);
}

// ═══════════════════════════════════════════════════════════════════════════
//  🎨 COLOR PAIRS - Status colors with backgrounds
// ═══════════════════════════════════════════════════════════════════════════

class StatusColors {
  // Confirmed - Green
  static const confirmedFg = AppTheme.accent_success;
  static const confirmedBg = Color(0x1910B981); // Green with alpha

  // Pending - Amber
  static const pendingFg = AppTheme.accent_warning;
  static const pendingBg = Color(0x19F59E0B); // Amber with alpha

  // Cancelled - Red
  static const cancelledFg = AppTheme.accent_danger;
  static const cancelledBg = Color(0x19EF4444); // Red with alpha

  // Paid - Green
  static const paidFg = AppTheme.accent_success;
  static const paidBg = Color(0x1910B981);

  // Unpaid - Orange
  static const unpaidFg = AppTheme.accent_orange;
  static const unpaidBg = Color(0x19F97316);

  // Info - Blue
  static const infoFg = AppTheme.accent_info;
  static const infoBg = Color(0x193B82F6);

  static Color getForeground(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'paid':
        return confirmedFg;
      case 'pending':
        return pendingFg;
      case 'cancelled':
      case 'unpaid':
        return cancelledFg;
      default:
        return infoFg;
    }
  }

  static Color getBackground(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'paid':
        return confirmedBg;
      case 'pending':
        return pendingBg;
      case 'cancelled':
      case 'unpaid':
        return cancelledBg;
      default:
        return infoBg;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  📝 TEXT STYLES - Semantic typography
// ═══════════════════════════════════════════════════════════════════════════

class TextStyles {
  // Page titles
  static final pageTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppTheme.text_primary,
    height: 1.2,
  );

  // Section headers
  static final sectionHeader = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppTheme.text_primary,
    height: 1.4,
  );

  // Card titles
  static final cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppTheme.text_primary,
  );

  // Regular body text
  static final bodyRegular = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppTheme.text_primary,
    height: 1.5,
  );

  // Secondary body text
  static final bodySecondary = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppTheme.text_secondary,
    height: 1.5,
  );

  // Small text
  static final bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppTheme.text_muted,
    height: 1.4,
  );

  // Label text
  static final label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppTheme.text_primary,
    letterSpacing: 0.5,
  );

  // Table header
  static final tableHeader = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppTheme.text_muted,
    letterSpacing: 0.8,
  );

  // Caption
  static final caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppTheme.text_muted,
  );
}
