import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/app_failure.dart';
import 'package:coffee_store/core/network/result.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/router/app_router.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:coffee_store/core/session/theme_mode_storage.dart';
import 'package:coffee_store/features/home/domain/entities/loyalty_summary.dart';
import 'package:coffee_store/features/qr/domain/repositories/qr_repository.dart';
import 'package:coffee_store/features/qr/presentation/pages/qr_page.dart';
import 'package:coffee_store/features/qr/presentation/widgets/animated_qr_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ConfigurableQrRepository implements QrRepository {
  _ConfigurableQrRepository(this.results);

  final List<Result<LoyaltySummary>> results;
  int _index = 0;

  @override
  Future<Result<LoyaltySummary>> fetchLoyaltySummary() async {
    final result =
        results[_index < results.length ? _index : results.length - 1];
    _index++;
    return result;
  }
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

  group('03 · QR Flow', () {
    testWidgets(
        '03A Authenticated renders AnimatedQrFrame, balance summary, and closes back to tab',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
        themeModeStorageOverride: InMemoryThemeModeStorage(
          initialThemeMode: ThemeMode.dark,
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      // Switch to Menu first to verify closing QR returns to previous tab
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('SELECT A CAFÉ · 4 BRANCHES'), findsOneWidget);

      // Tap center QR circle button in bottom nav bar
      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('My Bonus QR'), findsOneWidget);
      expect(find.text('Show at checkout to earn & spend'), findsOneWidget);
      expect(find.text('Ready for barista scan'), findsOneWidget);
      expect(find.byType(AnimatedQrFrame), findsOneWidget);
      expect(find.text('Member ID · #CS-4920'), findsOneWidget);
      expect(find.text('AVAILABLE BALANCE'), findsOneWidget);
      expect(find.text('1,450'), findsOneWidget);
      expect(find.text('12 QR visits · ≈ \$14.50 credit'), findsOneWidget);
      expect(find.text('5% Cashback'), findsOneWidget);
      expect(
        find.text('Screen brightness boosted automatically'),
        findsOneWidget,
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
      expect(scaffold.backgroundColor, const Color(0xFF111010));

      // Close returns cleanly to Menu
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('SELECT A CAFÉ · 4 BRANCHES'), findsOneWidget);
    });

    testWidgets(
        '03A Guest mode renders sign-in prompt, navigates to auth, and closes cleanly',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).last);
      await tester.pumpAndSettle();

      expect(find.text('My Bonus QR'), findsOneWidget);
      expect(find.text('Earn Bonuses on Every Cup'), findsOneWidget);
      expect(find.text('Sign In / Join'), findsOneWidget);
      expect(find.byType(AnimatedQrFrame), findsNothing);

      // Sign In / Join -> /auth/phone
      await tester.tap(find.text('Sign In / Join'));
      await tester.pumpAndSettle();
      expect(find.text('06A · Join — Phone Entry'), findsOneWidget);

      // Pop back to QR and close back to Home
      sl<AppRouter>().router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Nearby Branches'), findsOneWidget);
    });

    testWidgets('Light Mode adapts QR screen background and high-contrast card',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
        themeModeStorageOverride: InMemoryThemeModeStorage(
          initialThemeMode: ThemeMode.light,
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(
          of: find.byType(QrPage),
          matching: find.text('CS'),
        ),
        findsNWidgets(2),
      );
      expect(find.text('1,450'), findsOneWidget);
      expect(find.text('12 QR visits · ≈ \$14.50 credit'), findsOneWidget);
      expect(find.text('Member ID · #CS-4920'), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
      expect(scaffold.backgroundColor, const Color(0xFFF7F3ED));
    });

    testWidgets('QrPage localizes in Armenian (HY) and Russian (RU)',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Armenian
      await sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Իմ բոնուսային QR-ը'), findsOneWidget);
      expect(find.text('Պատրաստ է բարիստայի սկանավորմանը'), findsOneWidget);
      expect(find.text('Անդամի ID · #CS-4920'), findsOneWidget);
      expect(find.text('ՀԱՍԱՆԵԼԻ ՄՆԱՑՈՐԴ'), findsOneWidget);
      expect(find.text('12 QR այցելություն · ≈ \$14.50 բոնուս'), findsOneWidget);
      expect(
        find.text('Էկրանի պայծառությունն ավտոմատ բարձրացված է'),
        findsOneWidget,
      );

      // Russian
      await sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Мой бонусный QR'), findsOneWidget);
      expect(find.text('Готово к сканированию бариста'), findsOneWidget);
      expect(find.text('ID участника · #CS-4920'), findsOneWidget);
      expect(find.text('ДОСТУПНЫЙ БАЛАНС'), findsOneWidget);
      expect(find.text('12 QR-визитов · ≈ \$14.50 скидка'), findsOneWidget);
      expect(
        find.text('Яркость экрана повышена автоматически'),
        findsOneWidget,
      );
    });

    testWidgets('Failure state renders message and Retry recovers cleanly',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
        qrRepositoryOverride: _ConfigurableQrRepository([
          const Failure(NetworkFailure(message: 'QR offline error')),
          const Success(
            LoyaltySummary(
              points: 1450,
              cashbackPercent: 5,
              qrVisits: 12,
              conversionRateLabel: '100 pts = \$1.00',
              memberId: 'CS-4920',
              qrPayload: 'coffee_store:CS-4920',
            ),
          ),
        ]),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.qr_code_2_rounded).last);
      await tester.pumpAndSettle();

      expect(find.text('QR offline error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(AnimatedQrFrame), findsOneWidget);
      expect(find.text('1,450'), findsOneWidget);
    });
  });
}
