import 'package:flutter/material.dart';

import '../../flavors/partner_config.dart';
import 'app_colors.dart';
import 'app_radii.dart';
import 'app_typography.dart';

/// Builds the single partner ThemeData for a compiled flavor.
///
/// The app intentionally has no runtime light/dark mode toggle: every flavor
/// provides one fixed theme driven by its 6 base colors and opacity rules.
abstract final class AppTheme {
  static ThemeData build(PartnerConfig config) {
    final colors = AppColors.fromPalette(config.palette);
    final radii = AppRadii.fromConfig(config);
    final brightness = config.palette.brightness;
    final textTheme = AppTypography.buildTextTheme(
      displayFontFamily: config.displayFontFamily,
      bodyFontFamily: config.bodyFontFamily,
      colors: colors,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.accent,
      onSecondary: colors.onPrimary,
      error: AppColors.statusDanger,
      onError: colors.onPrimary,
      surface: colors.surface,
      onSurface: colors.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme,
      dividerColor: colors.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.barTranslucent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radii.cardBorderRadius,
          side: BorderSide(color: colors.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.subtleFill,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textHint),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: radii.cardBorderRadius,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radii.cardBorderRadius,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radii.cardBorderRadius,
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radii.cardBorderRadius,
          borderSide: const BorderSide(color: AppColors.statusDanger),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radii.card),
          ),
        ),
      ),
      extensions: [
        colors,
        radii,
      ],
    );
  }
}

/// Ergonomic accessors for partner theme tokens inside widgets.
extension AppThemeContextX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppRadii get radii => Theme.of(this).extension<AppRadii>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
