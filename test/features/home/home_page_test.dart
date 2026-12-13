import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/app_failure.dart';
import 'package:coffee_store/core/network/result.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/features/home/domain/entities/active_order_summary.dart';
import 'package:coffee_store/features/home/domain/entities/branch_entity.dart';
import 'package:coffee_store/features/home/domain/entities/home_overview.dart';
import 'package:coffee_store/features/home/domain/entities/loyalty_summary.dart';
import 'package:coffee_store/features/home/domain/repositories/home_repository.dart';
import 'package:coffee_store/flavors/configs/coffee_86_config.dart';
import 'package:coffee_store/flavors/configs/sport_cafe_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _ConfigurableHomeRepository implements HomeRepository {
  _ConfigurableHomeRepository(this.results);

  final List<Result<HomeOverview>> results;
  var _index = 0;

  @override
  Future<Result<HomeOverview>> fetchHomeOverview() async {
    final result = results[_index < results.length ? _index : results.length - 1];
    _index++;
    return result;
  }
}

HomeOverview _overviewWithOrderStatus(ActiveOrderStatus status) {
  final detail = switch (status) {
    ActiveOrderStatus.received => 'Waiting for barista · ~6 min',
    ActiveOrderStatus.processing => 'Barista is brewing · ~3 min',
    ActiveOrderStatus.ready => 'Pick up at Counter · #86-204',
  };

  return HomeOverview(
    loyalty: const LoyaltySummary(
      points: 1450,
      cashbackPercent: 5,
      qrVisits: 12,
      conversionRateLabel: '100 pts = \$1.00',
      memberId: '86-4920',
      qrPayload: 'coffee_86:86-4920',
    ),
    branches: const [
      BranchEntity(
        id: 'c86-kentron',
        name: 'Coffee 86 · Kentron',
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
      orderNumber: '#86-204',
      branchName: 'Kentron',
      itemCount: 2,
      status: status,
      statusDetail: detail,
    ),
    unreadNotificationsCount: 1,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() async {
    await sl.reset();
  });

  group('01 · Home Flow', () {
    testWidgets('01C Guest Multi-Branch renders guest card & 3 nearby branches',
        (tester) async {
      await configureDependencies(
        coffee86Config,
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp(config: coffee86Config));
      await tester.pumpAndSettle();

      expect(find.text('Coffee 86'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Earn Bonuses on Every Cup'), findsOneWidget);
      expect(find.text('Sign In / Join'), findsOneWidget);
      expect(find.text('Nearby Branches'), findsOneWidget);
      expect(find.text('See all (4) →'), findsOneWidget);
      expect(find.text('Coffee 86 · Kentron'), findsOneWidget);
      expect(find.text('Coffee 86 · Cascade'), findsOneWidget);
      expect(find.text('Coffee 86 · Northern Ave'), findsOneWidget);
    });

    testWidgets(
        '01A + 01D Logged-in Multi-Branch renders bonus card and opens QR sheet',
        (tester) async {
      await configureDependencies(
        coffee86Config,
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp(config: coffee86Config));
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
      expect(find.text('ID · 86-4920'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Your Bonus QR'), findsNothing);
    });

    testWidgets('01B Single-Branch Sport Cafe renders featured location card',
        (tester) async {
      await configureDependencies(
        sportCafeConfig,
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp(config: sportCafeConfig));
      await tester.pumpAndSettle();

      expect(find.text('Sport Cafe'), findsOneWidget);
      expect(find.text('Our Location'), findsOneWidget);
      expect(find.text('Sport Cafe · Flagship'), findsOneWidget);
      expect(find.text('Open Menu'), findsOneWidget);
      expect(find.text('Directions'), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFFF5F7F6));
    });

    testWidgets('01E / 01F / 01G Active Order Card renders each live status',
        (tester) async {
      for (final entry in [
        (ActiveOrderStatus.received, 'Order Received', 'NEW'),
        (ActiveOrderStatus.processing, 'Preparing Your Coffee', 'PROCESSING'),
        (ActiveOrderStatus.ready, 'Ready for Pickup!', 'READY'),
      ]) {
        await configureDependencies(
          coffee86Config,
          tokenStorageOverride: InMemoryTokenStorage(
            accessToken: 'token',
            refreshToken: 'refresh',
          ),
          homeRepositoryOverride: _ConfigurableHomeRepository([
            Success(_overviewWithOrderStatus(entry.$1)),
          ]),
        );

        await tester.pumpWidget(
          CoffeeStoreApp(key: UniqueKey(), config: coffee86Config),
        );
        await tester.pumpAndSettle();

        expect(find.text(entry.$2), findsOneWidget);
        expect(find.text(entry.$3), findsOneWidget);

        await sl.reset();
      }
    });

    testWidgets('Failure state renders message and Retry recovers cleanly',
        (tester) async {
      await configureDependencies(
        coffee86Config,
        tokenStorageOverride: InMemoryTokenStorage(),
        homeRepositoryOverride: _ConfigurableHomeRepository([
          const Failure(NetworkFailure(message: 'Offline test error')),
          Success(_overviewWithOrderStatus(ActiveOrderStatus.received)),
        ]),
      );

      await tester.pumpWidget(const CoffeeStoreApp(config: coffee86Config));
      await tester.pumpAndSettle();

      expect(find.text('Offline test error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Earn Bonuses on Every Cup'), findsOneWidget);
      expect(find.text('Coffee 86 · Kentron'), findsOneWidget);
    });
  });
}
