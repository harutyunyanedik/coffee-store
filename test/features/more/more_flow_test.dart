import 'package:coffee_store/app/app.dart';
import 'package:coffee_store/core/di/service_locator.dart';
import 'package:coffee_store/core/network/app_failure.dart';
import 'package:coffee_store/core/network/result.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:coffee_store/core/router/app_router.dart';
import 'package:coffee_store/core/router/app_routes.dart';
import 'package:coffee_store/core/session/app_session_cubit.dart';
import 'package:coffee_store/features/menu/domain/entities/checkout_options.dart';
import 'package:coffee_store/features/menu/presentation/cubit/menu_cubit.dart';
import 'package:coffee_store/features/more/domain/entities/more_overview.dart';
import 'package:coffee_store/features/more/domain/entities/saved_payment_method.dart';
import 'package:coffee_store/features/more/domain/entities/user_profile.dart';
import 'package:coffee_store/features/more/domain/repositories/more_repository.dart';
import 'package:coffee_store/features/more/presentation/widgets/app_language_bottom_sheet.dart';
import 'package:coffee_store/features/more/presentation/widgets/app_theme_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ConfigurableMoreRepository implements MoreRepository {
  _ConfigurableMoreRepository(this.results);

  final List<Result<MoreOverview>> results;
  int _index = 0;

  @override
  Future<Result<MoreOverview>> fetchMoreOverview() async {
    final result =
        results[_index < results.length ? _index : results.length - 1];
    _index++;
    return result;
  }

  @override
  Future<Result<UserProfile>> updateProfile(UserProfile profile) async {
    return Success<UserProfile>(profile);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    return const Success<void>(null);
  }
}

MoreOverview _sampleOverview() {
  return MoreOverview(
    appVersion: 'v1.0.0',
    profile: UserProfile(
      fullName: 'Ani Sargsyan',
      phoneNumber: '+374 91 22 44 88',
      email: 'ani.sargsyan@mail.am',
      birthday: DateTime(1998, 5, 14),
      memberId: 'CS-4920',
      bonusPoints: 1450,
    ),
    paymentMethods: const [
      SavedPaymentMethod(
        id: 'apple_pay',
        badgeText: 'Pay',
        title: 'Apple Pay',
        subtitle: 'Express default',
        type: SavedPaymentType.applePay,
      ),
    ],
    selectedPaymentMethodId: 'apple_pay',
    branchCount: 4,
    notificationsEnabled: true,
    supportEmail: 'support@coffeestore.am',
    supportPhone: '+374 10 55 44 33',
    supportHours: 'Daily · 08:00 – 22:00',
    aboutDescription: 'Coffee Store specialty roastery.',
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

  group('05 · More Flow', () {
    testWidgets(
        '05B More (Guest) renders guest header, navigates to Sign In, toggles notifications, and opens Branches',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('v1.0.0'), findsOneWidget);
      expect(find.text('Guest Account'), findsOneWidget);
      expect(
        find.text('Sign in to collect points & track orders'),
        findsOneWidget,
      );
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Profile Details'), findsNothing);
      expect(find.text('Payment Methods'), findsNothing);
      expect(find.text('Sign Out'), findsNothing);
      expect(find.text('4 Cafés'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('About Coffee Store'), findsOneWidget);

      // Toggle Notifications switch
      final switchFinder = find.byKey(const Key('more_notifications_switch'));
      expect(
        tester.getSemantics(switchFinder),
        matchesSemantics(
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
          label: 'Notifications',
        ),
      );
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(switchFinder),
        matchesSemantics(
          hasToggledState: true,
          isToggled: false,
          hasTapAction: true,
          label: 'Notifications',
        ),
      );

      // Branches & Hours navigates to Menu branch picker
      await tester.tap(find.text('Branches & Hours'));
      await tester.pumpAndSettle();
      expect(find.text('SELECT A CAFÉ · 4 BRANCHES'), findsOneWidget);

      // Return to More and tap Sign In -> /auth/phone
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('06A · Join — Phone Entry'), findsOneWidget);
    });

    testWidgets(
        '05A More (Logged In) renders member identity and Sign Out transitions to Guest',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('AS'), findsOneWidget);
      expect(find.text('Ani Sargsyan'), findsOneWidget);
      expect(find.text('+374 91 22 44 88'), findsOneWidget);
      expect(find.text('1,450 pts'), findsOneWidget);
      expect(find.text('Profile Details'), findsOneWidget);
      expect(find.text('Payment Methods'), findsOneWidget);
      expect(find.text('Apple Pay'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);

      await tester.ensureVisible(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();

      expect(find.text('Guest Account'), findsOneWidget);
      expect(find.text('Sign Out'), findsNothing);
    });

    testWidgets(
        '05E App Language Sheet switches EN -> HY -> RU and updates AppSessionCubit',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      // Open App Language sheet
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(find.text('App Language'), findsOneWidget);
      expect(find.text('Default · International'), findsOneWidget);
      expect(find.text('Hayeren · Armenia'), findsOneWidget);
      expect(find.text('Russian'), findsOneWidget);

      // Sheet opens on root navigator over the bottom nav bar (reaches screen bottom).
      final screenBottom = tester.getRect(find.byType(MaterialApp)).bottom;
      final sheetRect = tester.getRect(find.byType(AppLanguageBottomSheet));
      expect(sheetRect.bottom, equals(screenBottom));

      // Covered 'Home' tab is not hit-testable while the root sheet is open.
      expect(find.text('Home').hitTestable(), findsNothing);
      expect(find.text('Nearby Branches'), findsNothing);
      expect(find.text('Guest Account'), findsOneWidget);

      // Select Armenian (HY)
      await tester.tap(find.text('Armenian'));
      await tester.pumpAndSettle();

      expect(find.text('App Language'), findsNothing);
      expect(sl<AppSessionCubit>().state.locale, const Locale('hy'));

      // Verify Armenian bottom navigation & More translations
      expect(find.text('Գլխավոր'), findsOneWidget);
      expect(find.text('Մենյու'), findsOneWidget);
      expect(find.text('Պատվերներ'), findsOneWidget);
      expect(find.text('Ավելին'), findsNWidgets(2));
      expect(find.text('Հյուրի հաշիվ'), findsOneWidget);
      expect(find.text('4 սրճարան'), findsOneWidget);
      expect(find.text('Հայերեն'), findsOneWidget);
      expect(find.text('Տեսք'), findsOneWidget);
      expect(find.text('Coffee Store-ի մասին'), findsOneWidget);

      // Re-open in Armenian and select Russian (RU)
      await tester.tap(find.text('Լեզու'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ռուսերեն'));
      await tester.pumpAndSettle();

      expect(sl<AppSessionCubit>().state.locale, const Locale('ru'));

      // Verify Russian bottom navigation & More translations
      expect(find.text('Главная'), findsOneWidget);
      expect(find.text('Меню'), findsOneWidget);
      expect(find.text('Заказы'), findsOneWidget);
      expect(find.text('Ещё'), findsNWidgets(2));
      expect(find.text('Гостевой аккаунт'), findsOneWidget);
      expect(find.text('4 кофейни'), findsOneWidget);
      expect(find.text('Русский'), findsOneWidget);
      expect(find.text('Оформление'), findsOneWidget);
      expect(find.text('О Coffee Store'), findsOneWidget);
    });

    testWidgets(
        'Appearance sheet switches System -> Light -> Dark, updates theme & localizes in HY/RU',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      // Open Appearance sheet
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      expect(find.byType(AppThemeBottomSheet), findsOneWidget);
      expect(find.text('Match device setting'), findsOneWidget);
      expect(find.text('Warm oat cream palette'), findsOneWidget);
      expect(find.text('Espresso charcoal palette'), findsOneWidget);

      // Select Light -> #F7F3ED scaffold
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(sl<AppSessionCubit>().state.themeMode, ThemeMode.light);
      var scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
      expect(scaffold.backgroundColor, const Color(0xFFF7F3ED));

      // Re-open and select Dark -> #111010 scaffold
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(sl<AppSessionCubit>().state.themeMode, ThemeMode.dark);
      scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
      expect(scaffold.backgroundColor, const Color(0xFF111010));

      // Verify HY localization
      await sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pumpAndSettle();
      expect(find.text('Տեսք'), findsOneWidget);
      expect(find.text('Մութ'), findsOneWidget);
      await tester.tap(find.text('Տեսք'));
      await tester.pumpAndSettle();
      expect(find.text('Հավելվածի տեսքը'), findsOneWidget);
      expect(find.text('Համակարգային'), findsOneWidget);
      expect(find.text('Լուսավոր'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify RU localization
      await sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pumpAndSettle();
      expect(find.text('Оформление'), findsOneWidget);
      expect(find.text('Тёмная'), findsOneWidget);
      await tester.tap(find.text('Оформление'));
      await tester.pumpAndSettle();
      expect(find.text('Системная'), findsOneWidget);
      expect(find.text('Светлая'), findsOneWidget);
    });

    testWidgets(
        '05C Profile Details edits name & email, saves back to More, and Delete Account signs out',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile Details'));
      await tester.pumpAndSettle();

      expect(find.text('Member ID · #CS-4920'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('14 May 1998'), findsOneWidget);

      // Edit Full Name and Email
      await tester.enterText(
        find.byKey(const Key('profile_name_field')),
        'Nare Petrosyan',
      );
      await tester.enterText(
        find.byKey(const Key('profile_email_field')),
        'nare@coffeestore.am',
      );
      await tester.pumpAndSettle();

      expect(find.text('NP'), findsOneWidget);

      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      // Back on More with updated name & initials
      expect(find.text('Nare Petrosyan'), findsOneWidget);
      expect(find.text('NP'), findsOneWidget);

      // Re-open Profile Details and Delete Account
      await tester.tap(find.text('Profile Details'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Account?'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Guest Account'), findsOneWidget);
      expect(sl<AppSessionCubit>().state.isAuthenticated, isFalse);
    });

    testWidgets(
        '05D Payment Methods switches default method and + Add New Card adds & selects card',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Payment Methods'));
      await tester.pumpAndSettle();

      expect(find.text('SAVED PAYMENT METHODS'), findsOneWidget);
      expect(find.text('Visa •••• 4821'), findsOneWidget);
      expect(find.text('Mastercard •••• 9012'), findsOneWidget);
      expect(find.text('Cash at Counter'), findsOneWidget);
      expect(
        find.text('Payments are encrypted & shared across Coffee Store branches.'),
        findsOneWidget,
      );

      // Select Visa •••• 4821 -> updates More subtitle & MenuCubit payment method
      await tester.tap(find.text('Visa •••• 4821'));
      await tester.pumpAndSettle();
      expect(sl<MenuCubit>().state.paymentMethod, PaymentMethodOption.savedCard);

      // Add a new Mastercard
      await tester.tap(find.text('+ Add New Card'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add_card_number_field')),
        '5412 7512 3412 5678',
      );
      await tester.enterText(
        find.byKey(const Key('add_card_expiry_field')),
        '11/29',
      );
      await tester.tap(find.text('Save Card'));
      await tester.pumpAndSettle();

      expect(find.text('Mastercard •••• 5678'), findsOneWidget);
      expect(find.text('Expires 11/29'), findsOneWidget);

      // Navigate back to More and verify selected subtitle updated
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Mastercard •••• 5678'), findsOneWidget);
    });

    testWidgets('Failure state renders message and Retry recovers cleanly',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
        moreRepositoryOverride: _ConfigurableMoreRepository([
          const Failure(NetworkFailure(message: 'More offline error')),
          Success(_sampleOverview()),
        ]),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.text('More offline error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Guest Account'), findsOneWidget);
      expect(find.text('4 Cafés'), findsOneWidget);
    });

    testWidgets(
        'Logged-in More, Profile Details, and Payment Methods localize in HY and RU',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(
          accessToken: 'token',
          refreshToken: 'refresh',
        ),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      // Switch to Armenian
      sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ավելին'));
      await tester.pumpAndSettle();

      expect(find.text('1,450 միավ.'), findsOneWidget);
      expect(find.text('Անձնական տվյալներ'), findsOneWidget);
      expect(find.text('Վճարման եղանակներ'), findsOneWidget);
      expect(find.text('Դուրս գալ'), findsOneWidget);

      // Profile Details in Armenian
      await tester.tap(find.text('Անձնական տվյալներ'));
      await tester.pumpAndSettle();
      expect(find.text('Անդամի ID · #CS-4920'), findsOneWidget);
      expect(find.text('Հաստատված'), findsOneWidget);
      expect(find.text('14 Մայ 1998'), findsOneWidget);
      expect(find.text('Պահպանել փոփոխությունները'), findsOneWidget);
      expect(find.text('Ջնջել հաշիվը'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();

      // Payment Methods in Armenian
      await tester.tap(find.text('Վճարման եղանակներ'));
      await tester.pumpAndSettle();
      expect(find.text('ՊԱՀՊԱՆՎԱԾ ՎՃԱՐՄԱՆ ԵՂԱՆԱԿՆԵՐ'), findsOneWidget);
      expect(find.text('Արագ վճարում'), findsOneWidget);
      expect(find.text('Վավեր է մինչև 09/28'), findsOneWidget);
      expect(find.text('Կանխիկ տեղում'), findsOneWidget);
      expect(find.text('+ Ավելացնել նոր քարտ'), findsOneWidget);

      // Switch to Russian on Payment Methods
      sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pumpAndSettle();

      expect(find.text('Способы оплаты'), findsOneWidget);
      expect(find.text('СОХРАНЁННЫЕ СПОСОБЫ ОПЛАТЫ'), findsOneWidget);
      expect(find.text('Быстрая оплата'), findsOneWidget);
      expect(find.text('Действует до 09/28'), findsOneWidget);
      expect(find.text('Наличными на кассе'), findsOneWidget);
      expect(find.text('+ Добавить новую карту'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();

      // Profile Details in Russian
      await tester.tap(find.text('Данные профиля'));
      await tester.pumpAndSettle();
      expect(find.text('ID участника · #CS-4920'), findsOneWidget);
      expect(find.text('Подтверждён'), findsOneWidget);
      expect(find.text('14 мая 1998'), findsOneWidget);
      expect(find.text('Сохранить изменения'), findsOneWidget);
      expect(find.text('Удалить аккаунт'), findsOneWidget);
    });

    testWidgets(
        'Empty views (Menu search & Empty cart) localize in HY and RU',
        (tester) async {
      await configureDependencies(
        tokenStorageOverride: InMemoryTokenStorage(),
      );

      await tester.pumpWidget(const CoffeeStoreApp());
      await tester.pumpAndSettle();

      // Switch to Armenian and trigger empty Menu search
      sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Մենյու'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coffee Store · Kentron'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzzzzz');
      await tester.pumpAndSettle();

      expect(
        find.text('Ձեր որոնմանը համապատասխան խմիչքներ չեն գտնվել։'),
        findsOneWidget,
      );

      // Switch to Russian and check empty Menu search
      sl<AppSessionCubit>().setLocale(const Locale('ru'));
      await tester.pumpAndSettle();
      expect(
        find.text('По вашему запросу напитки не найдены.'),
        findsOneWidget,
      );

      // Navigate to Checkout with empty cart in Russian & Armenian
      sl<AppRouter>().router.push(AppRoutes.checkout);
      await tester.pumpAndSettle();
      expect(find.text('Ваша корзина пуста'), findsOneWidget);
      expect(
        find.text('Добавьте напитки из меню, чтобы оформить заказ навынос.'),
        findsOneWidget,
      );
      expect(find.text('Перейти в меню'), findsOneWidget);

      sl<AppSessionCubit>().setLocale(const Locale('hy'));
      await tester.pumpAndSettle();
      expect(find.text('Ձեր զամբյուղը դատարկ է'), findsOneWidget);
      expect(
        find.text(
          'Ավելացրեք խմիչքներ մենյուից՝ տեղում վերցնելու պատվեր ձևակերպելու համար։',
        ),
        findsOneWidget,
      );
      expect(find.text('Դիտել մենյուն'), findsOneWidget);
    });
  });
}
