import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/app_failure.dart';
import 'package:coffee_store/core/network/result.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:coffee_store/core/session/theme_mode_storage.dart';
import 'package:coffee_store/features/home/domain/entities/active_order_summary.dart';
import 'package:coffee_store/features/home/domain/entities/branch_entity.dart';
import 'package:coffee_store/features/home/domain/entities/home_overview.dart';
import 'package:coffee_store/features/home/domain/entities/loyalty_summary.dart';
import 'package:coffee_store/features/home/domain/repositories/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ConfigurableHomeRepository implements HomeRepository {
  _ConfigurableHomeRepository(this.results);

  final List<Result<HomeOverview>> results;
  var _index = 0;

  @override
  Future<Result<HomeOverview>> fetchHomeOverview() async {
    final result =
        results[_index < results.length ? _index : results.length - 1];
    _index++;
    return result;
  }
}

HomeOverview _overviewWithOrderStatus(ActiveOrderStatus status) {
  final detail = switch (status) {
    ActiveOrderStatus.received => 'Waiting for barista · ~6 min',
    ActiveOrderStatus.processing => 'Barista is brewing · ~3 min',
    ActiveOrderStatus.ready => 'Pick up at Counter · #CS-204',
  };

  return HomeOverview(
    loyalty: const LoyaltySummary(
      points: 1450,
      cashbackPercent: 5,
      qrVisits: 12,
      conversionRateLabel: '100 pts = \$1.00',
      memberId: 'CS-4920',
      qrPayload: 'coffee_store:CS-4920',
    ),
    branches: const [
      BranchEntity(
        id: 'cs-kentron',
        name: 'Coffee Store · Kentron',
        address: 'Saryan St 14',
        distanceLabel: '0.3 km',
        hoursLabel: 'Open · until 22:00',
        fullScheduleLabel: 'Daily · 08:00 – 22:00 · Ready in ~5 min',
        availability: BranchAvailability.open,
        photoAssetPath: 'assets/images/branch_kentron.png',
        isHighlighted: true,
      ),
    ],
    totalBranchCount: 4,
    activeOrder: ActiveOrderSummary(
      id: 'ord-204',
      orderNumber: '#CS-204',
      branchName: 'Kentron',
      itemCount: 2,
      status: status,
      statusDetail: detail,
    ),
    unreadNotificationsCount: 1,
  );
}

HomeOverview _singleBranchOverview() {
  return const HomeOverview(
    loyalty: LoyaltySummary(
      points: 1450,
      cashbackPercent: 5,
      qrVisits: 12,
      conversionRateLabel: '100 pts = \$1.00',
      memberId: 'CS-4920',
      qrPayload: 'coffee_store:CS-4920',
    ),
    branches: [
      BranchEntity(
        id: 'cs-kentron',
        name: 'Coffee Store · Kentron',
        address: 'Saryan St 14, Yerevan',
        distanceLabel: '0.3 km',
        hoursLabel: 'Open now',
        fullScheduleLabel: 'Daily · 08:00 – 22:00 · Ready in ~5 min',
        availability: BranchAvailability.open,
        photoAssetPath: 'assets/images/branch_kentron.png',
        isHighlighted: true,
      ),
    ],
    totalBranchCount: 1,
    activeOrder: null,
    unreadNotificationsCount: 1,
  );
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

  group('01 · Home Flow', () {
    testWidgets('01C Guest Multi-Branch renders guest card & 3 nearby branches',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      expect(find.text('Coffee Store'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Earn Bonuses on Every Cup'), findsOneWidget);
      expect(find.text('Sign In / Join'), findsOneWidget);
      expect(find.text('Nearby Branches'), findsOneWidget);
      expect(find.text('See all (4) →'), findsOneWidget);
      expect(find.text('Coffee Store · Kentron'), findsOneWidget);
      expect(find.text('Coffee Store · Cascade'), findsOneWidget);
      expect(find.text('Coffee Store · Northern Ave'), findsOneWidget);
    });

    testWidgets(
        '01A + 01D Logged-in Multi-Branch renders bonus card and opens QR sheet',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      expect(find.text('MY BONUSES'), findsOneWidget);
      expect(find.text('1,450'), findsOneWidget);
      expect(find.text('5% Cashback'), findsOneWidget);
      expect(find.text('12 QR visits'), findsOneWidget);
      expect(find.text('Open QR'), findsOneWidget);

      await tester.tap(find.text('Open QR'));
      await tester.pumpAndSettle();

      expect(find.text('Your Bonus QR'), findsOneWidget);
      expect(find.text('Show to barista at checkout'), findsOneWidget);
      expect(find.text('ID · CS-4920'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Your Bonus QR'), findsNothing);
    });

    testWidgets('01B Single-Branch in Light Mode renders featured location card',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        themeModeStorageOverride: InMemoryThemeModeStorage(
          initialThemeMode: ThemeMode.light,
        ),
        homeRepositoryOverride: _ConfigurableHomeRepository([
          Success(_singleBranchOverview()),
        ]),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      expect(find.text('Coffee Store'), findsOneWidget);
      expect(find.text('Our Location'), findsOneWidget);
      expect(find.text('Coffee Store · Kentron'), findsOneWidget);
      expect(find.text('Open Menu'), findsOneWidget);
      expect(find.text('Directions'), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFFF7F3ED));
    });

    testWidgets('01E / 01F / 01G Active Order Card renders each live status',
        (tester) async {
      for (final entry in [
        (ActiveOrderStatus.received, 'Order Received', 'NEW'),
        (ActiveOrderStatus.processing, 'Preparing Your Coffee', 'PROCESSING'),
        (ActiveOrderStatus.ready, 'Ready for Pickup!', 'READY'),
      ]) {
        await configureDependencies(
          tokenStorageOverride: InMemoryTokenStorage(
            accessToken: 'token',
            refreshToken: 'refresh',
          ),
          homeRepositoryOverride: _ConfigurableHomeRepository([
            Success(_overviewWithOrderStatus(entry.$1)),
          ]),
        );

        await tester.pumpWidget(CoffeeStoreApp(key: UniqueKey()));
        await tester.pumpAndSettle();

        expect(find.text(entry.$2), findsOneWidget);
        expect(find.text(entry.$3), findsOneWidget);

        await sl.reset();
      }
    });

    testWidgets('Failure state renders message and Retry recovers cleanly',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        homeRepositoryOverride: _ConfigurableHomeRepository([
          const Failure(NetworkFailure(message: 'Offline test error')),
          Success(_overviewWithOrderStatus(ActiveOrderStatus.received)),
        ]),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      expect(find.text('Offline test error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Earn Bonuses on Every Cup'), findsOneWidget);
      expect(find.text('Coffee Store · Kentron'), findsOneWidget);
    });

    testWidgets(
        '01C Guest Home localizes Sign in, Guest Bonus Card, Nearby Branches, See all, and Menu in HY and RU',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      // Armenian
      sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pumpAndSettle();

      expect(find.text('Մուտք'), findsOneWidget);
      expect(find.text('COFFEE STORE ԲՈՆՈՒՍՆԵՐ'), findsOneWidget);
      expect(find.text('5% քեշբեք'), findsOneWidget);
      expect(find.text('Կուտակեք բոնուսներ յուրաքանչյուր բաժակից'), findsOneWidget);
      expect(find.text('Մուտք / Գրանցվել'), findsOneWidget);
      expect(find.text('Մոտակա մասնաճյուղեր'), findsOneWidget);
      expect(find.text('Տեսնել բոլորը (4) →'), findsOneWidget);
      expect(find.text('Մենյու →'), findsNWidgets(3));

      // Russian
      sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pumpAndSettle();

      expect(find.text('Войти'), findsOneWidget);
      expect(find.text('БОНУСЫ COFFEE STORE'), findsOneWidget);
      expect(find.text('5% кешбэк'), findsOneWidget);
      expect(find.text('Получайте бонусы с каждой чашки'), findsOneWidget);
      expect(find.text('Войти / Регистрация'), findsOneWidget);
      expect(find.text('Ближайшие филиалы'), findsOneWidget);
      expect(find.text('Все (4) →'), findsOneWidget);
      expect(find.text('Меню →'), findsNWidgets(3));
    });

    testWidgets(
        '01A + 01D Logged-in Loyalty Bonus Card & QR Sheet localize in HY and RU',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      // Armenian
      sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pumpAndSettle();

      expect(find.text('ԻՄ ԲՈՆՈՒՍՆԵՐԸ'), findsOneWidget);
      expect(find.text('5% քեշբեք'), findsOneWidget);
      expect(find.text('միավ.'), findsOneWidget);
      expect(find.text('12 QR այցելություն'), findsOneWidget);
      expect(find.text('100 միավ. = \$1.00'), findsOneWidget);
      expect(find.text('Բացել QR'), findsOneWidget);

      await tester.tap(find.text('Բացել QR'));
      await tester.pumpAndSettle();
      expect(find.text('Ձեր բոնուսային QR-ը'), findsOneWidget);
      expect(find.text('Ցույց տվեք բարիստային դրամարկղում'), findsOneWidget);
      expect(find.text('Հասանելի մնացորդ'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Russian
      sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pumpAndSettle();

      expect(find.text('МОИ БОНУСЫ'), findsOneWidget);
      expect(find.text('5% кешбэк'), findsOneWidget);
      expect(find.text('б.'), findsOneWidget);
      expect(find.text('12 QR-визитов'), findsOneWidget);
      expect(find.text('100 б. = \$1.00'), findsOneWidget);
      expect(find.text('Открыть QR'), findsOneWidget);

      await tester.tap(find.text('Открыть QR'));
      await tester.pumpAndSettle();
      expect(find.text('Ваш бонусный QR'), findsOneWidget);
      expect(find.text('Покажите бариста на кассе'), findsOneWidget);
      expect(find.text('Доступный баланс'), findsOneWidget);
    });
  });
}
