import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:coffee_store/core/session/app_session_state.dart';
import 'package:coffee_store/core/session/theme_mode_storage.dart';
import 'package:coffee_store/features/splash/domain/entities/startup_check_result.dart';
import 'package:coffee_store/features/splash/domain/repositories/splash_repository.dart';
import 'package:coffee_store/features/splash/presentation/widgets/splash_brew_emblem.dart';
import 'package:coffee_store/features/splash/presentation/widgets/splash_pulse_dots.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSplashRepository implements SplashRepository {
  _FakeSplashRepository(this.result);

  final StartupCheckResult result;

  @override
  Future<StartupCheckResult> checkStartup() async => result;
}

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

  group('00 · Splash Light & Dark screens', () {
    testWidgets('Splash renders Dark mode (#111010) and transitions to Home',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        themeModeStorageOverride: InMemoryThemeModeStorage(
          initialThemeMode: ThemeMode.dark,
        ),
        splashMinimumDuration: const Duration(milliseconds: 100),
        autoInitializeSession: false,
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pump();

      expect(find.text('Coffee Store'), findsOneWidget);
      expect(find.text('SPECIALTY COFFEE · YEREVAN'), findsOneWidget);
      expect(find.text('Brewing your experience...'), findsOneWidget);
      expect(find.byType(SplashBrewEmblem), findsOneWidget);
      expect(find.byType(SplashPulseDots), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFF111010));

      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();

      expect(find.text('Nearby Branches'), findsOneWidget);
      expect(sl<AppSessionCubit>().state.authStatus, AuthStatus.guest);
    });

    testWidgets('Splash renders Light mode (#F7F3ED) and transitions to Home',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        themeModeStorageOverride: InMemoryThemeModeStorage(
          initialThemeMode: ThemeMode.light,
        ),
        splashMinimumDuration: const Duration(milliseconds: 100),
        autoInitializeSession: false,
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pump();

      expect(find.text('Coffee Store'), findsOneWidget);
      expect(find.text('SPECIALTY COFFEE · YEREVAN'), findsOneWidget);
      expect(find.text('Brewing your experience...'), findsOneWidget);
      expect(find.byType(SplashBrewEmblem), findsOneWidget);
      expect(find.byType(SplashPulseDots), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFFF7F3ED));

      await tester.pump(const Duration(milliseconds: 110));
      await tester.pumpAndSettle();

      expect(find.text('Nearby Branches'), findsOneWidget);
    });

    testWidgets('country restriction transitions from Splash to R01',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        splashRepositoryOverride:
            _FakeSplashRepository(const StartupCountryRestricted()),
        splashMinimumDuration: const Duration(milliseconds: 50),
        autoInitializeSession: false,
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pump();
      expect(find.text('Coffee Store'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(find.text('R01 · Country Not Available'), findsOneWidget);
    });

    testWidgets('app unavailable transitions from Splash to R02',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        splashRepositoryOverride:
            _FakeSplashRepository(const StartupAppUnavailable()),
        splashMinimumDuration: const Duration(milliseconds: 50),
        autoInitializeSession: false,
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pump();
      expect(find.text('Coffee Store'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(find.text('R02 · App Not Available'), findsOneWidget);
    });

    testWidgets('authenticated token transitions to Home as authenticated',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'valid_token',
          refreshToken: 'valid_refresh',
        ),
        splashMinimumDuration: const Duration(milliseconds: 50),
        autoInitializeSession: false,
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pump();
      expect(find.text('Coffee Store'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      expect(find.text('Nearby Branches'), findsOneWidget);
      expect(
        sl<AppSessionCubit>().state.authStatus,
        AuthStatus.authenticated,
      );
    });
  });
}
