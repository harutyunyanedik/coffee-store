import 'package:flutter/material.dart' show Locale, ThemeMode;

import '../../features/more/domain/entities/saved_payment_method.dart';
import 'app_localizations.dart';

class AppLocalizationsHy extends AppLocalizations {
  const AppLocalizationsHy();

  static const _months = [
    'Հնվ',
    'Փտր',
    'Մրտ',
    'Ապր',
    'Մայ',
    'Հնս',
    'Հլս',
    'Օգս',
    'Սեպ',
    'Հոկ',
    'Նոյ',
    'Դեկ',
  ];

  @override
  Locale get locale => const Locale('hy');

  // ── Bottom Navigation ───────────────────────────────────────────────────────
  @override
  String get navHome => 'Գլխավոր';

  @override
  String get navMenu => 'Մենյու';

  @override
  String get navQr => 'QR';

  @override
  String get navOrders => 'Պատվերներ';

  @override
  String get navMore => 'Ավելին';

  // ── 05A / 05B · More ────────────────────────────────────────────────────────
  @override
  String get moreTitle => 'Ավելին';

  @override
  String get guestAccountTitle => 'Հյուրի հաշիվ';

  @override
  String get guestAccountSubtitle =>
      'Մուտք գործեք միավորներ կուտակելու և պատվերներին հետևելու համար';

  @override
  String get signIn => 'Մուտք';

  @override
  String get signOut => 'Դուրս գալ';

  @override
  String pointsLabel(String formatted) => '$formatted միավ.';

  @override
  String get profileDetails => 'Անձնական տվյալներ';

  @override
  String get paymentMethods => 'Վճարման եղանակներ';

  @override
  String get branchesAndHours => 'Մասնաճյուղեր և ժամեր';

  @override
  String branchCountLabel(int count) => '$count սրճարան';

  @override
  String get language => 'Լեզու';

  @override
  String get appearance => 'Տեսք';

  @override
  String get notifications => 'Ծանուցումներ';

  @override
  String get helpAndSupport => 'Օգնություն և աջակցություն';

  @override
  String aboutPartner(String appName) => '$appName-ի մասին';

  @override
  String get termsAndPrivacy => 'Պայմաններ և գաղտնիություն';

  // ── 05C · Profile Details & Delete Account ──────────────────────────────────
  @override
  String get backLabel => 'Հետ';

  @override
  String memberIdLabel(String memberId) => 'Անդամի ID · #$memberId';

  @override
  String get fullNameLabel => 'ԱՆՈՒՆ ԱԶԳԱՆՈՒՆ';

  @override
  String get fullNameHint => 'Անուն Ազգանուն';

  @override
  String get phoneNumberLabel => 'ՀԵՌԱԽՈՍԱՀԱՄԱՐ';

  @override
  String get verifiedBadge => 'Հաստատված';

  @override
  String get emailAddressLabel => 'ԷԼ․ ՀԱՍՑԵ';

  @override
  String get emailAddressHint => 'Էլ․ հասցե';

  @override
  String get birthdayLabel => 'ԾՆՆԴՅԱՆ ՕՐ';

  @override
  String formatBirthday(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  @override
  String get saveChanges => 'Պահպանել փոփոխությունները';

  @override
  String get saving => 'Պահպանվում է...';

  @override
  String get deleteAccount => 'Ջնջել հաշիվը';

  @override
  String get deleteAccountDialogTitle => 'Ջնջե՞լ հաշիվը';

  @override
  String get deleteAccountDialogBody =>
      'Սա ընդմիշտ կջնջի ձեր պրոֆիլը, պահպանված քարտերը և բոնուսային միավորները։ Այս գործողությունը հնարավոր չէ հետարկել։';

  @override
  String get cancel => 'Չեղարկել';

  @override
  String get delete => 'Ջնջել';

  @override
  String get fullNameEmptyError => 'Անուն ազգանունը չի կարող դատարկ լինել։';

  @override
  String get invalidEmailError => 'Մուտքագրեք վավեր էլ․ հասցե։';

  // ── 05D · Payment Methods & Add Card ────────────────────────────────────────
  @override
  String get savedPaymentMethodsHeader => 'ՊԱՀՊԱՆՎԱԾ ՎՃԱՐՄԱՆ ԵՂԱՆԱԿՆԵՐ';

  @override
  String get addNewCardButton => '+ Ավելացնել նոր քարտ';

  @override
  String get addNewCardTitle => 'Ավելացնել նոր քարտ';

  @override
  String get cardNumberLabel => 'Քարտի համար';

  @override
  String get expiryLabel => 'Ժամկետ (ԱԱ/ՏՏ)';

  @override
  String get saveCard => 'Պահպանել քարտը';

  @override
  String get cardDigitsError => 'Մուտքագրեք առնվազն քարտի վերջին 4 թվերը։';

  @override
  String get cardExpiryError => 'Մուտքագրեք ժամկետը ԱԱ/ՏՏ ձևաչափով։';

  @override
  String paymentsEncryptedFooter(String appName) =>
      'Վճարումները գաղտնագրված են և գործում են $appName-ի բոլոր մասնաճյուղերում։';

  @override
  String paymentMethodTitle(SavedPaymentMethod method) {
    return switch (method.type) {
      SavedPaymentType.cash => 'Կանխիկ տեղում',
      _ => method.title,
    };
  }

  @override
  String paymentMethodSubtitle(SavedPaymentMethod method) {
    return switch (method.type) {
      SavedPaymentType.applePay => 'Արագ վճարում',
      SavedPaymentType.visa || SavedPaymentType.mastercard =>
        method.expiry != null
            ? 'Վավեր է մինչև ${method.expiry}'
            : method.subtitle,
      SavedPaymentType.cash => 'Վճարել ստանալիս',
    };
  }

  // ── 05E · App Language & Appearance Sheets ──────────────────────────────────
  @override
  String get appLanguageTitle => 'Հավելվածի լեզուն';

  @override
  String localeDisplayName(Locale targetLocale) {
    return switch (targetLocale.languageCode) {
      'en' => 'Անգլերեն',
      'hy' => 'Հայերեն',
      'ru' => 'Ռուսերեն',
      _ => targetLocale.languageCode.toUpperCase(),
    };
  }

  @override
  String localeSubtitle(Locale targetLocale) {
    return switch (targetLocale.languageCode) {
      'en' => 'Լռելյայն · Միջազգային',
      'hy' => 'Հայերեն · Հայաստան',
      'ru' => 'Русский',
      _ => targetLocale.languageCode,
    };
  }

  @override
  String get appAppearanceTitle => 'Հավելվածի տեսքը';

  @override
  String themeModeDisplayName(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Համակարգային',
      ThemeMode.light => 'Լուսավոր',
      ThemeMode.dark => 'Մութ',
    };
  }

  @override
  String themeModeSubtitle(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Հետևել սարքի կարգավորմանը',
      ThemeMode.light => 'Տաք կաթնագույն թեմա',
      ThemeMode.dark => 'Էսպրեսո մուգ թեմա',
    };
  }

  // ── More Info Sheets ────────────────────────────────────────────────────────
  @override
  String supportDescription(String appName) =>
      'Օգնությո՞ւն է պետք $appName-ի պատվերի կամ բոնուսային միավորների հարցում։';

  @override
  String get emailLabel => 'Էլ․ հասցե';

  @override
  String get phoneLabel => 'Հեռախոս';

  @override
  String get hoursLabel => 'Ժամեր';

  @override
  String get supportHoursDefault => 'Ամեն օր · 08:00 – 22:00';

  @override
  String get roasteryLabel => 'Բովարան';

  @override
  String get appVersionLabel => 'Հավելվածի տարբերակ';

  @override
  String get aboutAppDescription =>
      'Coffee Store-ը բովում է հատուկ սորտի սուրճի հատիկներ Երևանում՝ համադրելով ջերմ հյուրընկալությունը արագ բջջային պատվերի հետ։';

  @override
  String legalDescription(String appName) =>
      '$appName-ը օգտագործում է ձեր հեռախոսահամարը պատվերների ծանուցումների և բոնուսների համար։ Վճարման տվյալները տոկենացվում են և չեն պահվում բաց տեքստով։';

  @override
  String get termsOfServiceLabel => 'Օգտագործման պայմաններ';

  @override
  String get termsEffectiveValue => 'Ուժի մեջ է՝ դեկտ. 2026';

  @override
  String get privacyPolicyLabel => 'Գաղտնիության քաղաքականություն';

  @override
  String get privacyComplianceValue => 'GDPR և տեղական պահանջներ';

  // ── Empty Views & Fallbacks ─────────────────────────────────────────────────
  @override
  String get menuSearchEmpty => 'Ձեր որոնմանը համապատասխան խմիչքներ չեն գտնվել։';

  @override
  String get emptyCartTitle => 'Ձեր զամբյուղը դատարկ է';

  @override
  String get emptyCartSubtitle =>
      'Ավելացրեք խմիչքներ մենյուից՝ տեղում վերցնելու պատվեր ձևակերպելու համար։';

  @override
  String get browseMenu => 'Դիտել մենյուն';

  @override
  String get retry => 'Կրկին փորձել';

  @override
  String get unableToLoadHome => 'Չհաջողվեց բեռնել գլխավոր էջի տվյալները։';

  @override
  String get unableToLoadMenu => 'Չհաջողվեց բեռնել մենյուն։';

  @override
  String get unableToLoadSettings => 'Չհաջողվեց բեռնել կարգավորումները։';

  @override
  String get unableToLoadProfile => 'Չհաջողվեց բեռնել անձնական տվյալները։';

  @override
  String get unableToLoadPaymentMethods =>
      'Չհաջողվեց բեռնել վճարման եղանակները։';

  // ── 01 · Home ───────────────────────────────────────────────────────────────
  @override
  String get homeSignIn => 'Մուտք';

  @override
  String get nearbyBranches => 'Մոտակա մասնաճյուղեր';

  @override
  String seeAllBranches(int count) => 'Տեսնել բոլորը ($count) →';

  @override
  String get branchMenuCta => 'Մենյու →';

  @override
  String get ourLocation => 'Մեր հասցեն';

  @override
  String distanceAway(String distance) => '$distance հեռու';

  @override
  String get openMenu => 'Բացել մենյուն';

  @override
  String get directions => 'Երթուղի';

  @override
  String partnerBonusesLabel(String appName) =>
      '${appName.toUpperCase()} ԲՈՆՈՒՍՆԵՐ';

  @override
  String cashbackBadge(int percent) => '$percent% քեշբեք';

  @override
  String get earnBonusesTitle => 'Կուտակեք բոնուսներ յուրաքանչյուր բաժակից';

  @override
  String get earnBonusesSubtitle =>
      'Մուտք գործեք՝ ստանալու ձեր անձնական QR կոդը և կուտակելու բոնուսներ յուրաքանչյուր գնումից։';

  @override
  String get signInOrJoin => 'Մուտք / Գրանցվել';

  @override
  String get myBonusesLabel => 'ԻՄ ԲՈՆՈՒՍՆԵՐԸ';

  @override
  String get pointsUnit => 'միավ.';

  @override
  String get scanQrSubtitle =>
      'Սկանավորեք ձեր QR կոդը դրամարկղում՝ բոնուսներ կուտակելու և ծախսելու համար';

  @override
  String qrVisitsLabel(int visits) => '$visits QR այցելություն';

  @override
  String conversionRateText(String fallback) =>
      fallback.replaceAll('pts', pointsUnit);

  @override
  String get openQr => 'Բացել QR';

  @override
  String get yourBonusQr => 'Ձեր բոնուսային QR-ը';

  @override
  String get showToBarista => 'Ցույց տվեք բարիստային դրամարկղում';

  @override
  String get availableBalance => 'Հասանելի մնացորդ';

  @override
  String get qrBrightnessHint =>
      'Էկրանի պայծառությունը բարձրացված է · Թարմացվում է 60 վրկ-ը մեկ';

  // ── 03 · My Bonus QR (Full-Screen) ──────────────────────────────────────────
  @override
  String get myBonusQrTitle => 'Իմ բոնուսային QR-ը';

  @override
  String get qrScreenSubtitle => 'Ցույց տվեք դրամարկղում՝ կուտակելու և ծախսելու համար';

  @override
  String get readyForBaristaScan => 'Պատրաստ է բարիստայի սկանավորմանը';

  @override
  String get availableBalanceUpper => 'ՀԱՍԱՆԵԼԻ ՄՆԱՑՈՐԴ';

  @override
  String qrCreditSummary(int visits, String creditFormatted) =>
      '$visits QR այցելություն · ≈ $creditFormatted բոնուս';

  @override
  String get brightnessBoostedAuto =>
      'Էկրանի պայծառությունն ավտոմատ բարձրացված է';

  @override
  String get closeLabel => 'Փակել';

  @override
  String get unableToLoadQr => 'Չհաջողվեց բեռնել ձեր բոնուսային QR-ը։';
}
