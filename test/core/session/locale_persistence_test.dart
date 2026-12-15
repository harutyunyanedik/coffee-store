import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() async {
    await sl.reset();
  });

  group('Locale & ThemeMode persistence via SharedPreferences', () {
    testWidgets(
        'selecting language saves to SharedPreferences and restores on relaunch',
        (tester) async {
      SharedPreferences.setMockInitialValues({});

      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(CoffeeStoreApp(key: UniqueKey()));
      await tester.pumpAndSettle();

      // Open More -> Language -> select Armenian
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Armenian'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('coffee_store_locale'), 'hy');

      // Simulate full app restart (matching bootstrap: autoInitializeSession: false)
      await sl.reset();
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        splashMinimumDuration: const Duration(milliseconds: 50),
        autoInitializeSession: false,
      );

      expect(sl<AppSessionCubit>().state.locale, const Locale('hy'));

      await tester.pumpWidget(CoffeeStoreApp(key: UniqueKey()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      // Restored Armenian UI on Home & Bottom Nav
      expect(find.text('Մոտակա մասնաճյուղեր'), findsOneWidget);
      expect(find.text('Գլխավոր'), findsOneWidget);
      expect(find.text('Ավելին'), findsOneWidget);
    });

    testWidgets(
        'unsupported saved locale falls back to app default and signOut keeps locale',
        (tester) async {
      SharedPreferences.setMockInitialValues({'coffee_store_locale': 'fr'});

      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      expect(sl<AppSessionCubit>().state.locale, const Locale('en'));

      await tester.pumpWidget(CoffeeStoreApp(key: UniqueKey()));
      await tester.pumpAndSettle();

      // Switch to Russian and sign out
      await sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pumpAndSettle();
      await sl<AppSessionCubit>().signOut();
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('coffee_store_locale'), 'ru');
      expect(sl<AppSessionCubit>().state.locale, const Locale('ru'));
      expect(find.text('Ближайшие филиалы'), findsOneWidget);
    });

    testWidgets(
        'selecting appearance saves ThemeMode to SharedPreferences and restores on relaunch',
        (tester) async {
      SharedPreferences.setMockInitialValues({});

      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(CoffeeStoreApp(key: UniqueKey()));
      await tester.pumpAndSettle();

      expect(sl<AppSessionCubit>().state.themeMode, ThemeMode.system);

      // Open More -> Appearance -> select Light
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('coffee_store_theme_mode'), 'light');
      expect(sl<AppSessionCubit>().state.themeMode, ThemeMode.light);

      // Simulate full app restart
      await sl.reset();
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        splashMinimumDuration: const Duration(milliseconds: 50),
        autoInitializeSession: false,
      );

      expect(sl<AppSessionCubit>().state.themeMode, ThemeMode.light);

      await tester.pumpWidget(CoffeeStoreApp(key: UniqueKey()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.light);
    });
  });
}
