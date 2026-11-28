import 'package:flutter/material.dart';

/// Design tokens for the v1.3 "Mixed" look (Apple large titles and soft cards,
/// Material 3 navigation pill and pill buttons). Read with `AppPalette.of(context)`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.subtle,
    required this.muted,
    required this.border,
    required this.divider,
    required this.track,
    required this.thumb,
    required this.accent,
    required this.accentSoft,
    required this.accentInk,
    required this.accentMid,
    required this.hero,
    required this.heroMuted,
    required this.warnBg,
    required this.warnInk,
    required this.warnBorder,
    required this.goodBg,
    required this.goodInk,
    required this.goodBorder,
    required this.cardShadow,
  });

  final Color bg;
  final Color card;
  final Color ink;
  final Color subtle;
  final Color muted;
  final Color border;
  final Color divider;
  final Color track;
  final Color thumb;
  final Color accent;
  final Color accentSoft;
  final Color accentInk;
  final Color accentMid;
  final Color hero;
  final Color heroMuted;
  final Color warnBg;
  final Color warnInk;
  final Color warnBorder;
  final Color goodBg;
  final Color goodInk;
  final Color goodBorder;
  final List<BoxShadow> cardShadow;

  static const double radius = 20;
  static const double radiusSmall = 16;
  static const double radiusInner = 12;

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF2F4F8),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF0F172A),
    subtle: Color(0xFF374056),
    muted: Color(0xFF5B6478),
    border: Color(0xFFE3E7EF),
    divider: Color(0xFFE6EAF1),
    track: Color(0xFFE6EAF1),
    thumb: Color(0xFFFFFFFF),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFFE0E9FC),
    accentInk: Color(0xFF1A45A5),
    accentMid: Color(0xFF87A9F4),
    hero: Color(0xFF0B1F4D),
    heroMuted: Color(0xFFC7D4F2),
    warnBg: Color(0xFFFFF7E6),
    warnInk: Color(0xFF92400E),
    warnBorder: Color(0xFFF6DDB4),
    goodBg: Color(0xFFF1FBF5),
    goodInk: Color(0xFF166534),
    goodBorder: Color(0xFFCDEBD9),
    cardShadow: [
      BoxShadow(color: Color(0x120F172A), blurRadius: 3, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x0A0F172A), blurRadius: 1, offset: Offset(0, 1)),
    ],
  );

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF0B1120),
    card: Color(0xFF151E2E),
    ink: Color(0xFFF1F5F9),
    subtle: Color(0xFFC3CCDA),
    muted: Color(0xFF9AA6BA),
    border: Color(0xFF253047),
    divider: Color(0xFF2A3550),
    track: Color(0xFF232E42),
    thumb: Color(0xFF36435C),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFF132A5D),
    accentInk: Color(0xFF9DB9F6),
    accentMid: Color(0xFF1B429A),
    hero: Color(0xFF13285E),
    heroMuted: Color(0xFFB8C6EA),
    warnBg: Color(0xFF2A2112),
    warnInk: Color(0xFFF6C66B),
    warnBorder: Color(0xFF4A3714),
    goodBg: Color(0xFF10261A),
    goodInk: Color(0xFF7ED9A0),
    goodBorder: Color(0xFF1E4630),
    cardShadow: [],
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}
