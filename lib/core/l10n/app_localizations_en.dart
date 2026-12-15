import 'package:flutter/material.dart' show Locale, ThemeMode;

import '../../features/more/domain/entities/saved_payment_method.dart';
import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  const AppLocalizationsEn();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Locale get locale => const Locale('en');

  // ── Bottom Navigation ───────────────────────────────────────────────────────
  @override
  String get navHome => 'Home';

  @override
  String get navMenu => 'Menu';

  @override
  String get navQr => 'QR';

  @override
  String get navOrders => 'Orders';

  @override
  String get navMore => 'More';

  // ── 05A / 05B · More ────────────────────────────────────────────────────────
  @override
  String get moreTitle => 'More';

  @override
  String get guestAccountTitle => 'Guest Account';

  @override
  String get guestAccountSubtitle => 'Sign in to collect points & track orders';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String pointsLabel(String formatted) => '$formatted pts';

  @override
  String get profileDetails => 'Profile Details';

  @override
  String get paymentMethods => 'Payment Methods';

  @override
  String get branchesAndHours => 'Branches & Hours';

  @override
  String branchCountLabel(int count) =>
      count == 1 ? '1 Café' : '$count Cafés';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get notifications => 'Notifications';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String aboutPartner(String appName) => 'About $appName';

  @override
  String get termsAndPrivacy => 'Terms & Privacy Policy';

  // ── 05C · Profile Details & Delete Account ──────────────────────────────────
  @override
  String get backLabel => 'Back';

  @override
  String memberIdLabel(String memberId) => 'Member ID · #$memberId';

  @override
  String get fullNameLabel => 'FULL NAME';

  @override
  String get fullNameHint => 'Full Name';

  @override
  String get phoneNumberLabel => 'PHONE NUMBER';

  @override
  String get verifiedBadge => 'Verified';

  @override
  String get emailAddressLabel => 'EMAIL ADDRESS';

  @override
  String get emailAddressHint => 'Email Address';

  @override
  String get birthdayLabel => 'BIRTHDAY';

  @override
  String formatBirthday(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saving => 'Saving...';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountDialogTitle => 'Delete Account?';

  @override
  String get deleteAccountDialogBody =>
      'This permanently removes your profile, saved cards, and bonus balance. This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get fullNameEmptyError => 'Full name cannot be empty.';

  @override
  String get invalidEmailError => 'Enter a valid email address.';

  // ── 05D · Payment Methods & Add Card ────────────────────────────────────────
  @override
  String get savedPaymentMethodsHeader => 'SAVED PAYMENT METHODS';

  @override
  String get addNewCardButton => '+ Add New Card';

  @override
  String get addNewCardTitle => 'Add New Card';

  @override
  String get cardNumberLabel => 'Card Number';

  @override
  String get expiryLabel => 'Expiry (MM/YY)';

  @override
  String get saveCard => 'Save Card';

  @override
  String get cardDigitsError => 'Enter at least the last 4 card digits.';

  @override
  String get cardExpiryError => 'Enter expiry in MM/YY format.';

  @override
  String paymentsEncryptedFooter(String appName) =>
      'Payments are encrypted & shared across $appName branches.';

  @override
  String paymentMethodTitle(SavedPaymentMethod method) => method.title;

  @override
  String paymentMethodSubtitle(SavedPaymentMethod method) {
    return switch (method.type) {
      SavedPaymentType.applePay => 'Express default',
      SavedPaymentType.visa || SavedPaymentType.mastercard =>
        method.expiry != null ? 'Expires ${method.expiry}' : method.subtitle,
      SavedPaymentType.cash => 'Pay on pickup',
    };
  }

  // ── 05E · App Language & Appearance Sheets ──────────────────────────────────
  @override
  String get appLanguageTitle => 'App Language';

  @override
  String localeDisplayName(Locale targetLocale) {
    return switch (targetLocale.languageCode) {
      'en' => 'English',
      'hy' => 'Armenian',
      'ru' => 'Русский',
      _ => targetLocale.languageCode.toUpperCase(),
    };
  }

  @override
  String localeSubtitle(Locale targetLocale) {
    return switch (targetLocale.languageCode) {
      'en' => 'Default · International',
      'hy' => 'Hayeren · Armenia',
      'ru' => 'Russian',
      _ => targetLocale.languageCode,
    };
  }

  @override
  String get appAppearanceTitle => 'Appearance';

  @override
  String themeModeDisplayName(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }

  @override
  String themeModeSubtitle(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Match device setting',
      ThemeMode.light => 'Warm oat cream palette',
      ThemeMode.dark => 'Espresso charcoal palette',
    };
  }

  // ── More Info Sheets ────────────────────────────────────────────────────────
  @override
  String supportDescription(String appName) =>
      'Need help with a $appName pickup order or bonus points?';

  @override
  String get emailLabel => 'Email';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get hoursLabel => 'Hours';

  @override
  String get supportHoursDefault => 'Daily · 08:00 – 22:00';

  @override
  String get roasteryLabel => 'Roastery';

  @override
  String get appVersionLabel => 'App Version';

  @override
  String get aboutAppDescription =>
      'Coffee Store roasts single-origin specialty beans in small batches across Yerevan, pairing warm hospitality with skip-the-line mobile pickup.';

  @override
  String legalDescription(String appName) =>
      '$appName uses your phone number for pickup notifications and loyalty rewards. Payment credentials are tokenized and never stored in plain text.';

  @override
  String get termsOfServiceLabel => 'Terms of Service';

  @override
  String get termsEffectiveValue => 'Effective Dec 2026';

  @override
  String get privacyPolicyLabel => 'Privacy Policy';

  @override
  String get privacyComplianceValue => 'GDPR & Local Compliant';

  // ── Empty Views & Fallbacks ─────────────────────────────────────────────────
  @override
  String get menuSearchEmpty => 'No drinks match your search.';

  @override
  String get emptyCartTitle => 'Your cart is empty';

  @override
  String get emptyCartSubtitle =>
      'Add drinks from the menu to place a pickup order.';

  @override
  String get browseMenu => 'Browse Menu';

  @override
  String get retry => 'Retry';

  @override
  String get unableToLoadHome => 'Unable to load home overview.';

  @override
  String get unableToLoadMenu => 'Unable to load menu.';

  @override
  String get unableToLoadSettings => 'Unable to load settings.';

  @override
  String get unableToLoadProfile => 'Unable to load profile details.';

  @override
  String get unableToLoadPaymentMethods => 'Unable to load payment methods.';

  // ── 01 · Home ───────────────────────────────────────────────────────────────
  @override
  String get homeSignIn => 'Sign in';

  @override
  String get nearbyBranches => 'Nearby Branches';

  @override
  String seeAllBranches(int count) => 'See all ($count) →';

  @override
  String get branchMenuCta => 'Menu →';

  @override
  String get ourLocation => 'Our Location';

  @override
  String distanceAway(String distance) => '$distance away';

  @override
  String get openMenu => 'Open Menu';

  @override
  String get directions => 'Directions';

  @override
  String partnerBonusesLabel(String appName) =>
      '${appName.toUpperCase()} BONUSES';

  @override
  String cashbackBadge(int percent) => '$percent% Cashback';

  @override
  String get earnBonusesTitle => 'Earn Bonuses on Every Cup';

  @override
  String get earnBonusesSubtitle =>
      'Sign in to unlock your personal QR code and collect bonuses with every purchase.';

  @override
  String get signInOrJoin => 'Sign In / Join';

  @override
  String get myBonusesLabel => 'MY BONUSES';

  @override
  String get pointsUnit => 'pts';

  @override
  String get scanQrSubtitle =>
      'Scan your QR at checkout to collect & spend bonuses';

  @override
  String qrVisitsLabel(int visits) => '$visits QR visits';

  @override
  String conversionRateText(String fallback) => fallback;

  @override
  String get openQr => 'Open QR';

  @override
  String get yourBonusQr => 'Your Bonus QR';

  @override
  String get showToBarista => 'Show to barista at checkout';

  @override
  String get availableBalance => 'Available balance';

  @override
  String get qrBrightnessHint =>
      'Screen brightness boosted · Refreshes every 60s';

  // ── 03 · My Bonus QR (Full-Screen) ──────────────────────────────────────────
  @override
  String get myBonusQrTitle => 'My Bonus QR';

  @override
  String get qrScreenSubtitle => 'Show at checkout to earn & spend';

  @override
  String get readyForBaristaScan => 'Ready for barista scan';

  @override
  String get availableBalanceUpper => 'AVAILABLE BALANCE';

  @override
  String qrCreditSummary(int visits, String creditFormatted) =>
      '$visits QR visits · ≈ $creditFormatted credit';

  @override
  String get brightnessBoostedAuto =>
      'Screen brightness boosted automatically';

  @override
  String get closeLabel => 'Close';

  @override
  String get unableToLoadQr => 'Unable to load your bonus QR.';
}
