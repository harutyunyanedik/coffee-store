import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/config/app_config.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/result.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/session/theme_mode_storage.dart';
import 'package:coffee_store/features/menu/data/repositories/demo_menu_repository.dart';
import 'package:coffee_store/features/menu/domain/entities/cart_item.dart';
import 'package:coffee_store/features/menu/domain/entities/checkout_options.dart';
import 'package:coffee_store/features/menu/domain/entities/menu_branch.dart';
import 'package:coffee_store/features/menu/domain/entities/menu_catalog.dart';
import 'package:coffee_store/features/menu/domain/repositories/menu_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SingleBranchMenuRepository implements MenuRepository {
  final _delegate = DemoMenuRepository(AppConfig.standard);

  @override
  Future<Result<MenuCatalog>> fetchMenuCatalog() async {
    final res = await _delegate.fetchMenuCatalog();
    return switch (res) {
      Success(:final data) => Success(
          MenuCatalog(
            branches: [data.branches.first],
            categories: data.categories,
            drinks: data.drinks,
            availableBonusPoints: data.availableBonusPoints,
            cashbackPercent: data.cashbackPercent,
            regionLabel: data.regionLabel,
          ),
        ),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<PlacedOrderReceipt>> placeOrder({
    required MenuBranch branch,
    required List<CartItem> items,
    required PickupTimeOption pickupTime,
    required PaymentMethodOption paymentMethod,
    required int redeemedPoints,
    required double totalPaid,
    required int earnedPoints,
  }) {
    return _delegate.placeOrder(
      branch: branch,
      items: items,
      pickupTime: pickupTime,
      paymentMethod: paymentMethod,
      redeemedPoints: redeemedPoints,
      totalPaid: totalPaid,
      earnedPoints: earnedPoints,
    );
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

  group('02 · Menu Flow', () {
    testWidgets(
        '02B Select a Café -> 02C Branch Menu -> category filter & live search',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      // 02B Select a Café
      expect(find.text('SELECT A CAFÉ · 4 BRANCHES'), findsOneWidget);
      expect(find.text('Nearest'), findsOneWidget);
      expect(find.text('Coffee Store · Komitas'), findsOneWidget);

      // Select Coffee Store · Kentron -> 02C Branch Menu
      await tester.tap(find.text('Coffee Store · Kentron'));
      await tester.pumpAndSettle();

      expect(find.text('Switch café'), findsOneWidget);
      expect(find.text('HOT COFFEE · 4 ITEMS'), findsOneWidget);
      expect(find.text('Signature Cappuccino'), findsOneWidget);
      expect(find.text('Salted Caramel Oat Latte'), findsOneWidget);
      expect(find.text('Signature Flat White'), findsOneWidget);
      expect(find.text('Ethiopia V60 Pour Over'), findsOneWidget);

      // Filter by Iced Coffee
      await tester.tap(find.text('Iced Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('Iced Caramel Oat Latte'), findsOneWidget);
      expect(find.text('Cold Brew Tonic'), findsOneWidget);
      expect(find.text('Signature Cappuccino'), findsNothing);

      // Switch to All and search
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'V60');
      await tester.pumpAndSettle();

      expect(find.text('Ethiopia V60 Pour Over'), findsOneWidget);
      expect(find.text('Signature Flat White'), findsNothing);
    });

    testWidgets('02A Single-Branch in Light Mode renders menu directly',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        themeModeStorageOverride: InMemoryThemeModeStorage(
          initialThemeMode: ThemeMode.light,
        ),
        menuRepositoryOverride: _SingleBranchMenuRepository(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      expect(find.text('Switch café'), findsNothing);
      expect(find.text('Signature Cappuccino'), findsOneWidget);
      expect(find.text('Ready ~5 min'), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
      expect(scaffold.backgroundColor, const Color(0xFFF7F3ED));
    });

    testWidgets(
        '02D Drink Detail -> Cart -> 02E/02F Checkout -> 02G Confirm -> 02H Confirmed',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      // Open Menu and select Kentron
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coffee Store · Kentron'));
      await tester.pumpAndSettle();

      // Tap Signature Cappuccino -> 02D Drink Detail Sheet
      await tester.tap(find.text('Signature Cappuccino'));
      await tester.pumpAndSettle();

      expect(find.text('SIZE'), findsOneWidget);
      expect(find.text('MILK CHOICE'), findsOneWidget);
      expect(find.text('SUGAR CHOICE'), findsOneWidget);

      // Select Oat +$0.60 and 1 Spoon -> $4.50
      await tester.ensureVisible(find.text('Oat +\$0.60'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oat +\$0.60'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('1 Spoon'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 Spoon'));
      await tester.pumpAndSettle();

      expect(find.text('\$4.50 →'), findsOneWidget);

      // Add to cart -> floating View Cart pill appears
      await tester.tap(find.text('Add to Cart'));
      await tester.pumpAndSettle();

      expect(find.text('View Cart'), findsOneWidget);
      expect(find.text('\$4.50 →'), findsOneWidget);

      // Open Checkout -> 02F (Bonuses Off initially)
      await tester.tap(find.text('View Cart'));
      await tester.pumpAndSettle();

      expect(find.text('Your Order'), findsOneWidget);
      expect(find.text('Toggle on to redeem bonus points'), findsOneWidget);
      expect(find.text('\$4.50 →'), findsOneWidget);

      // Toggle Bonus Points ON -> 200 pts (-$2.00) -> $2.50
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('−\$2.00'), findsWidgets);
      expect(find.text('\$2.50 →'), findsOneWidget);

      // Tap Max -> 450 pts -> $0.00
      await tester.tap(find.text('Max'));
      await tester.pumpAndSettle();
      expect(find.text('\$0.00 →'), findsOneWidget);

      // Toggle OFF -> back to $4.50
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('\$4.50 →'), findsOneWidget);

      // Place Order -> 02G Confirm Order popup
      await tester.tap(find.text('Place Order · Pickup ASAP'));
      await tester.pumpAndSettle();

      expect(find.text('CONFIRM ORDER'), findsOneWidget);
      expect(find.text('Send Order to Barista?'), findsOneWidget);

      // Confirm & Pay -> 02H Order Confirmed popup
      await tester.tap(find.text('Confirm & Pay'));
      await tester.pumpAndSettle();

      expect(find.text('ORDER CONFIRMED'), findsOneWidget);
      expect(find.text('Order #CS-204'), findsOneWidget);

      // Track Order -> 04 · Orders
      await tester.tap(find.text('Track Order →'));
      await tester.pumpAndSettle();

      expect(find.text('04 · Orders'), findsOneWidget);
    });
  });
}
