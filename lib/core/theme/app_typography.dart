import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Builds Coffee Store typography using `Fraunces` (display) and
/// `Plus Jakarta Sans` (body).
abstract final class AppTypography {
  static const String displayFontFamily = 'Fraunces';
  static const String bodyFontFamily = 'Plus Jakarta Sans';

  static TextTheme buildTextTheme({
    String displayFontFamily = AppTypography.displayFontFamily,
    String bodyFontFamily = AppTypography.bodyFontFamily,
    required AppColors colors,
  }) {
    TextStyle display(
      double size,
      FontWeight weight, {
      double height = 1.2,
      double letterSpacing = -0.2,
    }) {
      return GoogleFonts.getFont(
        displayFontFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: colors.textPrimary,
      );
    }

    TextStyle body(
      double size,
      FontWeight weight, {
      double height = 1.4,
      double letterSpacing = 0,
      Color? color,
    }) {
      return GoogleFonts.getFont(
        bodyFontFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? colors.textPrimary,
      );
    }

    return TextTheme(
      displayLarge: display(32, FontWeight.w700, height: 1.15),
      displayMedium: display(26, FontWeight.w700, height: 1.18),
      displaySmall: display(22, FontWeight.w600, height: 1.2),
      headlineMedium: display(20, FontWeight.w600, height: 1.25),
      headlineSmall: display(18, FontWeight.w600, height: 1.25),
      titleLarge: body(17, FontWeight.w600, height: 1.3),
      titleMedium: body(15, FontWeight.w600, height: 1.35),
      titleSmall: body(13, FontWeight.w600, height: 1.35),
      bodyLarge: body(15, FontWeight.w400),
      bodyMedium: body(14, FontWeight.w400, color: colors.textSecondary),
      bodySmall: body(12, FontWeight.w400, color: colors.textSecondary),
      labelLarge: body(14, FontWeight.w600, letterSpacing: 0.1),
      labelMedium: body(12, FontWeight.w600, letterSpacing: 0.2),
      labelSmall: body(
        11,
        FontWeight.w600,
        letterSpacing: 0.4,
        color: colors.textSecondary,
      ),
    );
  }
}
