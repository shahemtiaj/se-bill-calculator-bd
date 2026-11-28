import 'package:flutter/material.dart';

/// App colour constants. New UI reads semantic tokens from AppPalette;
/// these remain for older widgets and are aligned to the v1.3 palette.
/// Primary: Electric Blue (#2563EB), Secondary: Sky Blue (#0EA5E9).
class AppColors {
  AppColors._();

  // Primary brand palette
  static const Color primary = Color(0xFF2563EB); // Electric Blue
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryContainer = Color(0xFFE0E9FC);
  static const Color onPrimaryContainer = Color(0xFF1A45A5);

  // Secondary palette
  static const Color secondary = Color(0xFF0EA5E9); // Sky Blue
  static const Color secondaryContainer = Color(0xFFE0F2FE);
  static const Color onSecondaryContainer = Color(0xFF0369A1);

  // Semantic feedback colors
  static const Color success = Color(0xFF10B981); // Emerald Green
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color onSuccessContainer = Color(0xFF065F46);

  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF92400E);

  static const Color error = Color(0xFFEF4444); // Rose
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF991B1B);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoContainer = Color(0xFFEFF6FF);
  static const Color onInfoContainer = Color(0xFF1E40AF);

  // Light neutral palette
  static const Color lightBackground = Color(0xFFF2F4F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE6EAF1);
  static const Color lightBorder = Color(0xFFE3E7EF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF5B6478);
  static const Color lightTextTertiary = Color(0xFF7A8399);

  // Dark neutral palette
  static const Color darkBackground = Color(0xFF0B1120); // Near-black deep navy
  static const Color darkSurface = Color(0xFF151E2E);
  static const Color darkSurfaceVariant = Color(0xFF232E42);
  static const Color darkBorder = Color(0xFF253047);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF9AA6BA);
  static const Color darkTextTertiary = Color(0xFF7D89A0);

  // Tariff Tier Accent Colors (restrained, modern)
  static const Color tierLifeline = Color(0xFF059669);
  static const Color tierFirst = Color(0xFF2563EB);
  static const Color tierSecond = Color(0xFF0284C7);
  static const Color tierThird = Color(0xFFD97706);
  static const Color tierFourth = Color(0xFFEA580C);
  static const Color tierFifth = Color(0xFFDC2626);
  static const Color tierSixth = Color(0xFF9333EA);
}
