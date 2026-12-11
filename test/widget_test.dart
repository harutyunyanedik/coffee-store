import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/theme/app_colors.dart';
import 'package:coffee_store/flavors/configs/coffee_86_config.dart';
import 'package:coffee_store/flavors/configs/sport_cafe_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('Coffee 86 flavor boots with dark single theme', (tester) async {
    await configureDependencies(
      coffee86Config,
      tokenStorageOverride: InMemoryTokenStorage(),
    );

    await tester.pumpWidget(const CoffeeStoreApp(config: coffee86Config));
    await tester.pumpAndSettle();

    expect(find.text('86 · Coffee 86'), findsOneWidget);
    expect(find.text('01 · Home'), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.darkTheme, isNull);
    expect(
      materialApp.theme?.extension<AppColors>()?.primary,
      const Color(0xFFD99B52),
    );
  });

  testWidgets('Sport Cafe flavor boots with light single theme', (tester) async {
    await configureDependencies(
      sportCafeConfig,
      tokenStorageOverride: InMemoryTokenStorage(),
    );

    await tester.pumpWidget(const CoffeeStoreApp(config: sportCafeConfig));
    await tester.pumpAndSettle();

    expect(find.text('SC · Sport Cafe'), findsOneWidget);
    expect(find.text('01 · Home'), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.darkTheme, isNull);
    expect(
      materialApp.theme?.extension<AppColors>()?.primary,
      const Color(0xFF16A34A),
    );
  });
}
