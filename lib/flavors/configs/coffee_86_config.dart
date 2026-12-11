import 'package:flutter/material.dart';

import '../partner_config.dart';
import '../partner_flavor.dart';
import '../partner_palette.dart';

/// Default flavor configuration: Coffee 86 (Modern Dark).
const PartnerConfig coffee86Config = PartnerConfig(
  flavor: PartnerFlavor.coffee86,
  partnerId: 'coffee_86',
  appName: 'Coffee 86',
  tagline: 'SPECIALTY COFFEE · YEREVAN',
  badgeCode: '86',
  apiBaseUrl: String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.coffeestore.app/v1',
  ),
  palette: PartnerPalette(
    primary: Color(0xFFD99B52),
    accent: Color(0xFFC85A32),
    background: Color(0xFF111010),
    surface: Color(0xFF1C1A19),
    onSurface: Color(0xFFF5F2EE),
    onPrimary: Color(0xFF111010),
  ),
  displayFontFamily: 'Fraunces',
  bodyFontFamily: 'Plus Jakarta Sans',
  cardRadius: 16,
  buttonRadius: 999,
  chipRadius: 999,
  defaultLocale: Locale('en'),
  supportedLocales: [
    Locale('en'),
    Locale('hy'),
    Locale('ru'),
  ],
);
