import 'package:flutter/material.dart';

import '../partner_config.dart';
import '../partner_flavor.dart';
import '../partner_palette.dart';

/// Partner flavor configuration: Sport Cafe (Fresh Light).
const PartnerConfig sportCafeConfig = PartnerConfig(
  flavor: PartnerFlavor.sportCafe,
  partnerId: 'sport_cafe',
  appName: 'Sport Cafe',
  tagline: 'FRESH FUEL · YEREVAN',
  badgeCode: 'SC',
  apiBaseUrl: String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.coffeestore.app/v1',
  ),
  palette: PartnerPalette(
    primary: Color(0xFF16A34A),
    accent: Color(0xFFF97316),
    background: Color(0xFFF5F7F6),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF111827),
    onPrimary: Color(0xFFFFFFFF),
  ),
  displayFontFamily: 'Space Grotesk',
  bodyFontFamily: 'Inter',
  cardRadius: 14,
  buttonRadius: 12,
  chipRadius: 999,
  defaultLocale: Locale('en'),
  supportedLocales: [
    Locale('en'),
    Locale('hy'),
    Locale('ru'),
  ],
);
