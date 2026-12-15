import 'dart:ui';

import 'package:equatable/equatable.dart';

/// Immutable configuration for the Coffee Store application.
class AppConfig extends Equatable {
  const AppConfig({
    required this.appId,
    required this.appName,
    required this.tagline,
    required this.badgeCode,
    required this.apiBaseUrl,
    required this.defaultLocale,
    required this.supportedLocales,
  });

  static const AppConfig standard = AppConfig(
    appId: 'coffee_store',
    appName: 'Coffee Store',
    tagline: 'SPECIALTY COFFEE · YEREVAN',
    badgeCode: 'CS',
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.coffeestore.app/v1',
    ),
    defaultLocale: Locale('en'),
    supportedLocales: [
      Locale('en'),
      Locale('hy'),
      Locale('ru'),
    ],
  );

  final String appId;
  final String appName;
  final String tagline;
  final String badgeCode;
  final String apiBaseUrl;
  final Locale defaultLocale;
  final List<Locale> supportedLocales;

  @override
  List<Object?> get props => [
        appId,
        appName,
        tagline,
        badgeCode,
        apiBaseUrl,
        defaultLocale,
        supportedLocales,
      ];
}
