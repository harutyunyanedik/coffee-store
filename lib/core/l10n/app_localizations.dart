import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';

import '../../features/more/domain/entities/saved_payment_method.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hy.dart';
import 'app_localizations_ru.dart';

/// Application localization contract supporting English (`en`), Armenian (`hy`),
/// and Russian (`ru`).
abstract class AppLocalizations {
  const AppLocalizations();

  Locale get locale;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizationsEn();
  }

  // ── Bottom Navigation ───────────────────────────────────────────────────────
  String get navHome;
  String get navMenu;
  String get navQr;
  String get navOrders;
  String get navMore;

  // ── 05A / 05B · More ────────────────────────────────────────────────────────
  String get moreTitle;
  String get guestAccountTitle;
  String get guestAccountSubtitle;
  String get signIn;
  String get signOut;
  String pointsLabel(String formatted);
  String get profileDetails;
  String get paymentMethods;
  String get branchesAndHours;
  String branchCountLabel(int count);
  String get language;
  String get appearance;
  String get notifications;
  String get helpAndSupport;
  String aboutPartner(String appName);
  String get termsAndPrivacy;

  // ── 05C · Profile Details & Delete Account ──────────────────────────────────
  String get backLabel;
  String memberIdLabel(String memberId);
  String get fullNameLabel;
  String get fullNameHint;
  String get phoneNumberLabel;
  String get verifiedBadge;
  String get emailAddressLabel;
  String get emailAddressHint;
  String get birthdayLabel;
  String formatBirthday(DateTime date);
  String get saveChanges;
  String get saving;
  String get deleteAccount;
  String get deleteAccountDialogTitle;
  String get deleteAccountDialogBody;
  String get cancel;
  String get delete;
  String get fullNameEmptyError;
  String get invalidEmailError;

  // ── 05D · Payment Methods & Add Card ────────────────────────────────────────
  String get savedPaymentMethodsHeader;
  String get addNewCardButton;
  String get addNewCardTitle;
  String get cardNumberLabel;
  String get expiryLabel;
  String get saveCard;
  String get cardDigitsError;
  String get cardExpiryError;
  String paymentsEncryptedFooter(String appName);
  String paymentMethodTitle(SavedPaymentMethod method);
  String paymentMethodSubtitle(SavedPaymentMethod method);

  // ── 05E · App Language & Appearance Sheets ──────────────────────────────────
  String get appLanguageTitle;
  String localeDisplayName(Locale targetLocale);
  String localeSubtitle(Locale targetLocale);
  String get appAppearanceTitle;
  String themeModeDisplayName(ThemeMode mode);
  String themeModeSubtitle(ThemeMode mode);

  // ── More Info Sheets ────────────────────────────────────────────────────────
  String supportDescription(String appName);
  String get emailLabel;
  String get phoneLabel;
  String get hoursLabel;
  String get supportHoursDefault;
  String get roasteryLabel;
  String get appVersionLabel;
  String get aboutAppDescription;
  String legalDescription(String appName);
  String get termsOfServiceLabel;
  String get termsEffectiveValue;
  String get privacyPolicyLabel;
  String get privacyComplianceValue;

  // ── Empty Views & Fallbacks ─────────────────────────────────────────────────
  String get menuSearchEmpty;
  String get emptyCartTitle;
  String get emptyCartSubtitle;
  String get browseMenu;
  String get retry;
  String get unableToLoadHome;
  String get unableToLoadMenu;
  String get unableToLoadSettings;
  String get unableToLoadProfile;
  String get unableToLoadPaymentMethods;

  // ── 01 · Home ───────────────────────────────────────────────────────────────
  String get homeSignIn;
  String get nearbyBranches;
  String seeAllBranches(int count);
  String get branchMenuCta;
  String get ourLocation;
  String distanceAway(String distance);
  String get openMenu;
  String get directions;
  String partnerBonusesLabel(String appName);
  String cashbackBadge(int percent);
  String get earnBonusesTitle;
  String get earnBonusesSubtitle;
  String get signInOrJoin;
  String get myBonusesLabel;
  String get pointsUnit;
  String get scanQrSubtitle;
  String qrVisitsLabel(int visits);
  String conversionRateText(String fallback);
  String get openQr;
  String get yourBonusQr;
  String get showToBarista;
  String get availableBalance;
  String get qrBrightnessHint;

  // ── 03 · My Bonus QR (Full-Screen) ──────────────────────────────────────────
  String get myBonusQrTitle;
  String get qrScreenSubtitle;
  String get readyForBaristaScan;
  String get availableBalanceUpper;
  String qrCreditSummary(int visits, String creditFormatted);
  String get brightnessBoostedAuto;
  String get closeLabel;
  String get unableToLoadQr;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return const ['en', 'hy', 'ru'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    final instance = switch (locale.languageCode) {
      'hy' => const AppLocalizationsHy(),
      'ru' => const AppLocalizationsRu(),
      _ => const AppLocalizationsEn(),
    };
    return SynchronousFuture<AppLocalizations>(instance);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}

/// Ergonomic accessor for localized strings inside widgets.
extension AppLocalizationsContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
