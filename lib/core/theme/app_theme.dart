import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_palette.dart';

/// v1.3 "Mixed" theme: Apple-style large titles, grouped soft cards and grey
/// segmented controls, with Material 3 navigation pill and pill buttons.
class AppTheme {
  AppTheme._();

  /// Poppins for Latin text, Hind Siliguri for Bangla. Both are bundled in
  /// assets/fonts under the SIL Open Font License (OFL-Poppins.txt, OFL.txt).
  /// Flutter draws each character with the first font that has it, so Bangla
  /// letters, Bangla digits and the taka sign fall through to Hind Siliguri.
  static const String fontFamily = 'Poppins';
  static const String banglaFontFamily = 'HindSiliguri';

  static const List<String> fontFallback = [
    banglaFontFamily,
    'Noto Sans Bengali',
    'Roboto',
    'sans-serif',
  ];

  static ThemeData get lightTheme => _build(AppPalette.light, Brightness.light);
  static ThemeData get darkTheme => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: Colors.white,
      primaryContainer: p.accentSoft,
      onPrimaryContainer: p.accentInk,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: isDark ? const Color(0xFF0C4A6E) : AppColors.secondaryContainer,
      onSecondaryContainer: isDark ? const Color(0xFFBAE6FD) : AppColors.onSecondaryContainer,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: isDark ? const Color(0xFF7F1D1D) : AppColors.errorContainer,
      onErrorContainer: isDark ? const Color(0xFFFECACA) : AppColors.onErrorContainer,
      surface: p.card,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      surfaceContainerLowest: p.card,
      surfaceContainerLow: p.card,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.card,
      surfaceContainerHighest: p.track,
      outline: isDark ? const Color(0xFF3A4660) : const Color(0xFFC4CAD6),
      outlineVariant: p.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      scaffoldBackgroundColor: p.bg,
      extensions: [p],
    );

    final pill = WidgetStateProperty.all<OutlinedBorder>(const StadiumBorder());

    return base.copyWith(
      textTheme: _buildTextTheme(base.textTheme, p),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppPalette.radius),
          side: BorderSide(color: isDark ? p.border : Colors.transparent),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? p.track : const Color(0xFFF5F7FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.radiusInner),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.radiusInner),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.radiusInner),
          borderSide: BorderSide(color: p.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.radiusInner),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.radiusInner),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: TextStyle(color: p.muted, fontSize: 14, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary, fontSize: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? p.track : p.accent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? p.muted : Colors.white,
          ),
          minimumSize: WidgetStateProperty.all(const Size(64, 52)),
          shape: pill,
          elevation: WidgetStateProperty.all(0),
          textStyle: WidgetStateProperty.all(
            const TextStyle(fontFamily: fontFamily, fontFamilyFallback: fontFallback, fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.accentInk,
          backgroundColor: p.accentSoft,
          side: BorderSide.none,
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: fontFamily, fontFamilyFallback: fontFallback, fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accentInk,
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(fontFamily: fontFamily, fontFamilyFallback: fontFallback, fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: pill,
          side: WidgetStateProperty.all(BorderSide(color: scheme.outline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.accentSoft : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.accentInk : p.subtle,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.track,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.card,
        indicatorColor: p.accentSoft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final on = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: on ? FontWeight.w700 : FontWeight.w500,
            color: on ? p.accentInk : p.subtle,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final on = states.contains(WidgetState.selected);
          return IconThemeData(color: on ? p.accentInk : p.subtle, size: 24);
        }),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontFamilyFallback: fontFallback, color: p.ink, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF2B3650) : const Color(0xFF1E2638),
        contentTextStyle: const TextStyle(fontFamily: fontFamily, fontFamilyFallback: fontFallback, color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      listTileTheme: ListTileThemeData(iconColor: p.accentInk),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base, AppPalette p) {
    TextStyle apply(TextStyle? style, {required double size, required FontWeight weight, double? letterSpacing}) {
      return (style ?? const TextStyle()).copyWith(
        color: p.ink,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
      );
    }

    return base.copyWith(
      displayLarge: apply(base.displayLarge, size: 40, weight: FontWeight.w700, letterSpacing: -0.5),
      displayMedium: apply(base.displayMedium, size: 34, weight: FontWeight.w700, letterSpacing: -0.5),
      displaySmall: apply(base.displaySmall, size: 28, weight: FontWeight.w700),
      headlineLarge: apply(base.headlineLarge, size: 30, weight: FontWeight.w700, letterSpacing: -0.3),
      headlineMedium: apply(base.headlineMedium, size: 30, weight: FontWeight.w700, letterSpacing: -0.3),
      headlineSmall: apply(base.headlineSmall, size: 22, weight: FontWeight.w700),
      titleLarge: apply(base.titleLarge, size: 18, weight: FontWeight.w700),
      titleMedium: apply(base.titleMedium, size: 15, weight: FontWeight.w600),
      titleSmall: apply(base.titleSmall, size: 13, weight: FontWeight.w600),
      bodyLarge: apply(base.bodyLarge, size: 16, weight: FontWeight.w400),
      bodyMedium: apply(base.bodyMedium, size: 14, weight: FontWeight.w400),
      bodySmall: apply(base.bodySmall, size: 12, weight: FontWeight.w400),
      labelLarge: apply(base.labelLarge, size: 14, weight: FontWeight.w600),
      labelMedium: apply(base.labelMedium, size: 12, weight: FontWeight.w500),
      labelSmall: apply(base.labelSmall, size: 11, weight: FontWeight.w500),
    );
  }
}
