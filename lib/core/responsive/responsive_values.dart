import 'package:flutter/material.dart';
import 'responsive_layout.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  RESPONSIVE SPACING & TYPOGRAPHY
// ═══════════════════════════════════════════════════════════════════════════════

/// Responsive spacing values
class RSpacing {
  static double page(BuildContext context) => responsiveValue(
        context,
        mobile: 16.0,
        tablet: 24.0,
        desktop: 32.0,
      );

  static double card(BuildContext context) => responsiveValue(
        context,
        mobile: 14.0,
        tablet: 16.0,
        desktop: 20.0,
      );

  static double sectionGap(BuildContext context) => responsiveValue(
        context,
        mobile: 16.0,
        tablet: 20.0,
        desktop: 24.0,
      );

  static double itemGap(BuildContext context) => responsiveValue(
        context,
        mobile: 8.0,
        tablet: 10.0,
        desktop: 12.0,
      );
}

/// Responsive font sizes
class RFontSize {
  static double pageTitle(BuildContext context) => responsiveValue(
        context,
        mobile: 24.0,
        tablet: 28.0,
        desktop: 34.0,
      );

  static double sectionTitle(BuildContext context) => responsiveValue(
        context,
        mobile: 16.0,
        tablet: 17.0,
        desktop: 18.0,
      );

  static double body(BuildContext context) => responsiveValue(
        context,
        mobile: 13.0,
        tablet: 13.0,
        desktop: 14.0,
      );

  static double label(BuildContext context) => responsiveValue(
        context,
        mobile: 11.0,
        tablet: 11.0,
        desktop: 12.0,
      );
}

/// Responsive icon sizes
class RIconSize {
  static double nav(BuildContext context) => responsiveValue(
        context,
        mobile: 20.0,
        tablet: 20.0,
        desktop: 18.0,
      );

  static double stat(BuildContext context) => responsiveValue(
        context,
        mobile: 18.0,
        tablet: 20.0,
        desktop: 20.0,
      );
}
