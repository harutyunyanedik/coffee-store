import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/router/app_router.dart';
import 'package:coffee_store/core/router/app_routes.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:coffee_store/core/session/app_session_state.dart';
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

  group('AppRouter reactive guards & 5-tab shell', () {
    testWidgets('redirects /splash -> /home after initialization', (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        splashMinimumDuration: const Duration(milliseconds: 50),
        autoInitializeSession: false,
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pump();
      expect(find.text('Brewing your experience...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      expect(find.text('Nearby Branches'), findsOneWidget);
    });

    testWidgets('redirects to restriction modals when restricted',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();
      expect(find.text('Nearby Branches'), findsOneWidget);

      sl<AppSessionCubit>().setRestriction(AppStartupStatus.countryRestricted);
      await tester.pumpAndSettle();
      expect(find.text('R01 · Country Not Available'), findsOneWidget);

      sl<AppSessionCubit>().setRestriction(AppStartupStatus.appUnavailable);
      await tester.pumpAndSettle();
      expect(find.text('R02 · App Not Available'), findsOneWidget);
    });

    testWidgets('guards protected routes for guests and allows authenticated',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      final router = sl<AppRouter>().router;

      // Guest visiting protected /profile redirects to phone entry.
      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('06A · Join — Phone Entry'), findsOneWidget);

      // Marking authenticated redirects away from /auth/* to /home,
      // and subsequently allows visiting /profile.
      sl<AppSessionCubit>().markAuthenticated();
      await tester.pumpAndSettle();
      expect(find.text('Nearby Branches'), findsOneWidget);

      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('Profile Details'), findsOneWidget);
    });

    testWidgets('navigates across all 5 bottom navigation branches',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();
      expect(find.text('Nearby Branches'), findsOneWidget);

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('SELECT A CAFÉ · 4 BRANCHES'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('My Bonus QR'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('04 · Orders'), findsOneWidget);

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.text('Guest Account'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Nearby Branches'), findsOneWidget);
    });
  });
}
