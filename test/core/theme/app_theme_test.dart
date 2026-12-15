import 'package:coffee_store/core/theme/app_colors.dart';
import 'package:coffee_store/core/theme/app_radii.dart';
import 'package:coffee_store/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppTheme Light & Dark palettes + opacity rules', () {
    testWidgets('AppTheme.light() builds Warm Oat Cream light theme',
        (tester) async {
      final theme = AppTheme.light();
      final colors = theme.extension<AppColors>()!;
      final radii = theme.extension<AppRadii>()!;

      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF7F3ED));
      expect(colors.primary, const Color(0xFFA15E17));
      expect(colors.accent, const Color(0xFFB84A24));
      expect(colors.background, const Color(0xFFF7F3ED));
      expect(colors.surface, const Color(0xFFFFFFFF));
      expect(colors.onSurface, const Color(0xFF1C1917));
      expect(colors.onPrimary, const Color(0xFFFFFFFF));

      expect(radii.card, 16);
      expect(radii.button, 999);
      expect(radii.chip, 999);
    });

    testWidgets('AppTheme.dark() builds Espresso Charcoal dark theme',
        (tester) async {
      final theme = AppTheme.dark();
      final colors = theme.extension<AppColors>()!;
      final radii = theme.extension<AppRadii>()!;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF111010));
      expect(colors.primary, const Color(0xFFD99B52));
      expect(colors.accent, const Color(0xFFC85A32));
      expect(colors.background, const Color(0xFF111010));
      expect(colors.surface, const Color(0xFF1C1A19));
      expect(colors.onSurface, const Color(0xFFF5F2EE));
      expect(colors.onPrimary, const Color(0xFF111010));

      expect(radii.card, 16);
      expect(radii.button, 999);
      expect(radii.chip, 999);
    });

    test('secondary shades derive strictly via opacity multipliers in both modes',
        () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        expect(colors.textPrimary, colors.onSurface);
        expect(colors.textSecondary.a, closeTo(0.64, 0.01));
        expect(colors.textHint.a, closeTo(0.40, 0.01));
        expect(colors.iconInactive.a, closeTo(0.40, 0.01));
        expect(colors.border.a, closeTo(0.12, 0.01));
        expect(colors.divider.a, closeTo(0.12, 0.01));
        expect(colors.subtleFill.a, closeTo(0.06, 0.01));
        expect(colors.primarySoft.a, closeTo(0.12, 0.01));
        expect(colors.primaryDisabled.a, closeTo(0.38, 0.01));
        expect(colors.accentSoft.a, closeTo(0.16, 0.01));
        expect(colors.onPrimaryMuted.a, closeTo(0.72, 0.01));
        expect(colors.barTranslucent.a, closeTo(0.90, 0.01));

        expect(AppColors.statusSuccess, const Color(0xFF2E7D5B));
        expect(AppColors.statusWarning, const Color(0xFFD97706));
        expect(AppColors.statusDanger, const Color(0xFFC53B3B));
        expect(colors.statusSuccessSoft.a, closeTo(0.14, 0.01));
        expect(colors.statusWarningSoft.a, closeTo(0.14, 0.01));
        expect(colors.statusDangerSoft.a, closeTo(0.14, 0.01));
      }
    });
  });
}
