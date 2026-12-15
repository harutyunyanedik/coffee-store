import 'package:flutter/material.dart';

/// ThemeExtension exposing the 6 base colors for Light and Dark modes and all
/// secondary shades derived strictly via opacity multipliers.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.onPrimary,
  });

  /// Warm Oat Cream light palette.
  static const AppColors light = AppColors(
    primary: Color(0xFFA15E17),
    accent: Color(0xFFB84A24),
    background: Color(0xFFF7F3ED),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1C1917),
    onPrimary: Color(0xFFFFFFFF),
  );

  /// Espresso Charcoal dark palette.
  static const AppColors dark = AppColors(
    primary: Color(0xFFD99B52),
    accent: Color(0xFFC85A32),
    background: Color(0xFF111010),
    surface: Color(0xFF1C1A19),
    onSurface: Color(0xFFF5F2EE),
    onPrimary: Color(0xFF111010),
  );

  // ── 6 Base Colors ──────────────────────────────────────────────────────────
  final Color primary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color onSurface;
  final Color onPrimary;

  // ── Opacity-Derived Shades (strictly from the 6 base colors) ──────────────
  /// on-surface @ 100%: primary text & active icons.
  Color get textPrimary => onSurface;

  /// on-surface @ 64%: secondary text & descriptions.
  Color get textSecondary => onSurface.withValues(alpha: 0.64);

  /// on-surface @ 40%: hints, placeholders, inactive icons.
  Color get textHint => onSurface.withValues(alpha: 0.40);

  /// on-surface @ 40%: inactive navigation/list icons.
  Color get iconInactive => onSurface.withValues(alpha: 0.40);

  /// on-surface @ 12%: borders & outlines.
  Color get border => onSurface.withValues(alpha: 0.12);

  /// on-surface @ 12%: horizontal/vertical dividers.
  Color get divider => onSurface.withValues(alpha: 0.12);

  /// on-surface @ 6%: subtle neutral fills (inputs, pills).
  Color get subtleFill => onSurface.withValues(alpha: 0.06);

  /// primary @ 12%: soft primary tint (selected row, active chip backdrop).
  Color get primarySoft => primary.withValues(alpha: 0.12);

  /// primary @ 38%: disabled primary CTA state.
  Color get primaryDisabled => primary.withValues(alpha: 0.38);

  /// accent @ 16%: soft accent tint (thumbs, promos).
  Color get accentSoft => accent.withValues(alpha: 0.16);

  /// on-primary @ 72%: subtitle on brand/primary surface.
  Color get onPrimaryMuted => onPrimary.withValues(alpha: 0.72);

  /// background @ 90%: translucent sticky bottom/top bar.
  Color get barTranslucent => background.withValues(alpha: 0.90);

  // ── Fixed Platform Status Colors (shared across Light & Dark) ─────────────
  static const Color statusSuccess = Color(0xFF2E7D5B);
  static const Color statusWarning = Color(0xFFD97706);
  static const Color statusDanger = Color(0xFFC53B3B);

  Color get statusSuccessSoft => statusSuccess.withValues(alpha: 0.14);
  Color get statusWarningSoft => statusWarning.withValues(alpha: 0.14);
  Color get statusDangerSoft => statusDanger.withValues(alpha: 0.14);

  @override
  AppColors copyWith({
    Color? primary,
    Color? accent,
    Color? background,
    Color? surface,
    Color? onSurface,
    Color? onPrimary,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      onPrimary: onPrimary ?? this.onPrimary,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      onSurface: Color.lerp(onSurface, other.onSurface, t) ?? onSurface,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
    );
  }
}
