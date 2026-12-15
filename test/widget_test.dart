import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:coffee_store/core/session/theme_mode_storage.dart';
import 'package:coffee_store/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('CoffeeStoreApp wires both Light and Dark themes and switches modes',
      (tester) async {
    await configureDependencies(
      tokenStorageOverride: InMemoryTokenStorage(),
      themeModeStorageOverride: InMemoryThemeModeStorage(
        initialThemeMode: ThemeMode.light,
      ),
    );

    await tester.pumpWidget(const CoffeeStoreApp());
    await tester.pumpAndSettle();

    expect(find.text('Coffee Store'), findsOneWidget);
    expect(find.text('Nearby Branches'), findsOneWidget);

    var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      materialApp.theme?.extension<AppColors>()?.primary,
      const Color(0xFFA15E17),
    );
    expect(
      materialApp.darkTheme?.extension<AppColors>()?.primary,
      const Color(0xFFD99B52),
    );
    expect(materialApp.themeMode, ThemeMode.light);

    var scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, const Color(0xFFF7F3ED));

    await sl<AppSessionCubit>().setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);

    scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, const Color(0xFF111010));
  });
}
