import 'package:flutter/material.dart' show Locale, ThemeMode;

import '../../features/more/domain/entities/saved_payment_method.dart';
import 'app_localizations.dart';

class AppLocalizationsRu extends AppLocalizations {
  const AppLocalizationsRu();

  static const _months = [
    'янв',
    'фев',
    'мар',
    'апр',
    'мая',
    'июн',
    'июл',
    'авг',
    'сен',
    'окт',
    'ноя',
    'дек',
  ];

  @override
  Locale get locale => const Locale('ru');

  // ── Bottom Navigation ───────────────────────────────────────────────────────
  @override
  String get navHome => 'Главная';

  @override
  String get navMenu => 'Меню';

  @override
  String get navQr => 'QR';

  @override
  String get navOrders => 'Заказы';

  @override
  String get navMore => 'Ещё';

  // ── 05A / 05B · More ────────────────────────────────────────────────────────
  @override
  String get moreTitle => 'Ещё';

  @override
  String get guestAccountTitle => 'Гостевой аккаунт';

  @override
  String get guestAccountSubtitle =>
      'Войдите, чтобы копить бонусы и отслеживать заказы';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String pointsLabel(String formatted) => '$formatted б.';

  @override
  String get profileDetails => 'Данные профиля';

  @override
  String get paymentMethods => 'Способы оплаты';

  @override
  String get branchesAndHours => 'Филиалы и часы';

  @override
  String branchCountLabel(int count) {
    final mod100 = count % 100;
    final mod10 = count % 10;
    if (mod100 >= 11 && mod100 <= 14) {
      return '$count кофеен';
    }
    if (mod10 == 1) {
      return '$count кофейня';
    }
    if (mod10 >= 2 && mod10 <= 4) {
      return '$count кофейни';
    }
    return '$count кофеен';
  }

  @override
  String get language => 'Язык';

  @override
  String get appearance => 'Оформление';

  @override
  String get notifications => 'Уведомления';

  @override
  String get helpAndSupport => 'Помощь и поддержка';

  @override
  String aboutPartner(String appName) => 'О $appName';

  @override
  String get termsAndPrivacy => 'Условия и конфиденциальность';

  // ── 05C · Profile Details & Delete Account ──────────────────────────────────
  @override
  String get backLabel => 'Назад';

  @override
  String memberIdLabel(String memberId) => 'ID участника · #$memberId';

  @override
  String get fullNameLabel => 'ПОЛНОЕ ИМЯ';

  @override
  String get fullNameHint => 'Полное имя';

  @override
  String get phoneNumberLabel => 'НОМЕР ТЕЛЕФОНА';

  @override
  String get verifiedBadge => 'Подтверждён';

  @override
  String get emailAddressLabel => 'ЭЛ. ПОЧТА';

  @override
  String get emailAddressHint => 'Эл. почта';

  @override
  String get birthdayLabel => 'ДЕНЬ РОЖДЕНИЯ';

  @override
  String formatBirthday(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get saving => 'Сохранение...';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountDialogTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountDialogBody =>
      'Это навсегда удалит ваш профиль, сохранённые карты и бонусный баланс. Это действие нельзя отменить.';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get fullNameEmptyError => 'Имя не может быть пустым.';

  @override
  String get invalidEmailError => 'Введите корректный адрес эл. почты.';

  // ── 05D · Payment Methods & Add Card ────────────────────────────────────────
  @override
  String get savedPaymentMethodsHeader => 'СОХРАНЁННЫЕ СПОСОБЫ ОПЛАТЫ';

  @override
  String get addNewCardButton => '+ Добавить новую карту';

  @override
  String get addNewCardTitle => 'Добавить новую карту';

  @override
  String get cardNumberLabel => 'Номер карты';

  @override
  String get expiryLabel => 'Срок действия (ММ/ГГ)';

  @override
  String get saveCard => 'Сохранить карту';

  @override
  String get cardDigitsError => 'Введите как минимум последние 4 цифры карты.';

  @override
  String get cardExpiryError => 'Введите срок действия в формате ММ/ГГ.';

  @override
  String paymentsEncryptedFooter(String appName) =>
      'Платежи защищены шифрованием и доступны во всех филиалах $appName.';

  @override
  String paymentMethodTitle(SavedPaymentMethod method) {
    return switch (method.type) {
      SavedPaymentType.cash => 'Наличными на кассе',
      _ => method.title,
    };
  }

  @override
  String paymentMethodSubtitle(SavedPaymentMethod method) {
    return switch (method.type) {
      SavedPaymentType.applePay => 'Быстрая оплата',
      SavedPaymentType.visa || SavedPaymentType.mastercard =>
        method.expiry != null
            ? 'Действует до ${method.expiry}'
            : method.subtitle,
      SavedPaymentType.cash => 'Оплата при получении',
    };
  }

  // ── 05E · App Language & Appearance Sheets ──────────────────────────────────
  @override
  String get appLanguageTitle => 'Язык приложения';

  @override
  String localeDisplayName(Locale targetLocale) {
    return switch (targetLocale.languageCode) {
      'en' => 'Английский',
      'hy' => 'Армянский',
      'ru' => 'Русский',
      _ => targetLocale.languageCode.toUpperCase(),
    };
  }

  @override
  String localeSubtitle(Locale targetLocale) {
    return switch (targetLocale.languageCode) {
      'en' => 'По умолчанию · Международный',
      'hy' => 'Հայերեն · Армения',
      'ru' => 'Русский',
      _ => targetLocale.languageCode,
    };
  }

  @override
  String get appAppearanceTitle => 'Оформление';

  @override
  String themeModeDisplayName(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Системная',
      ThemeMode.light => 'Светлая',
      ThemeMode.dark => 'Тёмная',
    };
  }

  @override
  String themeModeSubtitle(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Как на устройстве',
      ThemeMode.light => 'Тёплая светлая палитра',
      ThemeMode.dark => 'Тёмная эспрессо-палитра',
    };
  }

  // ── More Info Sheets ────────────────────────────────────────────────────────
  @override
  String supportDescription(String appName) =>
      'Нужна помощь с заказом навынос или бонусами в $appName?';

  @override
  String get emailLabel => 'Эл. почта';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get hoursLabel => 'Часы работы';

  @override
  String get supportHoursDefault => 'Ежедневно · 08:00 – 22:00';

  @override
  String get roasteryLabel => 'Обжарка';

  @override
  String get appVersionLabel => 'Версия приложения';

  @override
  String get aboutAppDescription =>
      'Coffee Store обжаривает спешелти-зёрна небольшими партиями в Ереване, сочетая тёплое гостеприимство с быстрым мобильным заказом без очереди.';

  @override
  String legalDescription(String appName) =>
      '$appName использует ваш номер телефона для уведомлений о заказах и начисления бонусов. Платёжные данные токенизируются и не хранятся в открытом виде.';

  @override
  String get termsOfServiceLabel => 'Условия использования';

  @override
  String get termsEffectiveValue => 'Действуют с дек. 2026';

  @override
  String get privacyPolicyLabel => 'Политика конфиденциальности';

  @override
  String get privacyComplianceValue => 'Соответствие GDPR и законам';

  // ── Empty Views & Fallbacks ─────────────────────────────────────────────────
  @override
  String get menuSearchEmpty => 'По вашему запросу напитки не найдены.';

  @override
  String get emptyCartTitle => 'Ваша корзина пуста';

  @override
  String get emptyCartSubtitle =>
      'Добавьте напитки из меню, чтобы оформить заказ навынос.';

  @override
  String get browseMenu => 'Перейти в меню';

  @override
  String get retry => 'Повторить';

  @override
  String get unableToLoadHome => 'Не удалось загрузить главную страницу.';

  @override
  String get unableToLoadMenu => 'Не удалось загрузить меню.';

  @override
  String get unableToLoadSettings => 'Не удалось загрузить настройки.';

  @override
  String get unableToLoadProfile => 'Не удалось загрузить данные профиля.';

  @override
  String get unableToLoadPaymentMethods =>
      'Не удалось загрузить способы оплаты.';

  // ── 01 · Home ───────────────────────────────────────────────────────────────
  @override
  String get homeSignIn => 'Войти';

  @override
  String get nearbyBranches => 'Ближайшие филиалы';

  @override
  String seeAllBranches(int count) => 'Все ($count) →';

  @override
  String get branchMenuCta => 'Меню →';

  @override
  String get ourLocation => 'Наш адрес';

  @override
  String distanceAway(String distance) => 'в $distance';

  @override
  String get openMenu => 'Открыть меню';

  @override
  String get directions => 'Маршрут';

  @override
  String partnerBonusesLabel(String appName) =>
      'БОНУСЫ ${appName.toUpperCase()}';

  @override
  String cashbackBadge(int percent) => '$percent% кешбэк';

  @override
  String get earnBonusesTitle => 'Получайте бонусы с каждой чашки';

  @override
  String get earnBonusesSubtitle =>
      'Войдите, чтобы открыть личный QR-код и копить бонусы с каждой покупки.';

  @override
  String get signInOrJoin => 'Войти / Регистрация';

  @override
  String get myBonusesLabel => 'МОИ БОНУСЫ';

  @override
  String get pointsUnit => 'б.';

  @override
  String get scanQrSubtitle =>
      'Сканируйте QR на кассе, чтобы копить и списывать бонусы';

  @override
  String qrVisitsLabel(int visits) {
    final mod100 = visits % 100;
    final mod10 = visits % 10;
    if (mod100 >= 11 && mod100 <= 14) {
      return '$visits QR-визитов';
    }
    if (mod10 == 1) {
      return '$visits QR-визит';
    }
    if (mod10 >= 2 && mod10 <= 4) {
      return '$visits QR-визита';
    }
    return '$visits QR-визитов';
  }

  @override
  String conversionRateText(String fallback) =>
      fallback.replaceAll('pts', pointsUnit);

  @override
  String get openQr => 'Открыть QR';

  @override
  String get yourBonusQr => 'Ваш бонусный QR';

  @override
  String get showToBarista => 'Покажите бариста на кассе';

  @override
  String get availableBalance => 'Доступный баланс';

  @override
  String get qrBrightnessHint =>
      'Яркость экрана повышена · Обновляется каждые 60 с';

  // ── 03 · My Bonus QR (Full-Screen) ──────────────────────────────────────────
  @override
  String get myBonusQrTitle => 'Мой бонусный QR';

  @override
  String get qrScreenSubtitle => 'Покажите на кассе, чтобы копить и списывать';

  @override
  String get readyForBaristaScan => 'Готово к сканированию бариста';

  @override
  String get availableBalanceUpper => 'ДОСТУПНЫЙ БАЛАНС';

  @override
  String qrCreditSummary(int visits, String creditFormatted) =>
      '${qrVisitsLabel(visits)} · ≈ $creditFormatted скидка';

  @override
  String get brightnessBoostedAuto => 'Яркость экрана повышена автоматически';

  @override
  String get closeLabel => 'Закрыть';

  @override
  String get unableToLoadQr => 'Не удалось загрузить ваш бонусный QR.';
}
