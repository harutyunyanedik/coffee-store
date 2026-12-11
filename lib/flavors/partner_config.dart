import 'dart:ui';

import 'package:equatable/equatable.dart';

import 'partner_flavor.dart';
import 'partner_palette.dart';

/// Immutable configuration defining a white-label partner flavor build.
class PartnerConfig extends Equatable {
  const PartnerConfig({
    required this.flavor,
    required this.partnerId,
    required this.appName,
    required this.tagline,
    required this.badgeCode,
    required this.apiBaseUrl,
    required this.palette,
    required this.displayFontFamily,
    required this.bodyFontFamily,
    required this.cardRadius,
    required this.buttonRadius,
    required this.chipRadius,
    required this.defaultLocale,
    required this.supportedLocales,
  });

  final PartnerFlavor flavor;
  final String partnerId;
  final String appName;
  final String tagline;
  final String badgeCode;
  final String apiBaseUrl;
  final PartnerPalette palette;
  final String displayFontFamily;
  final String bodyFontFamily;
  final double cardRadius;
  final double buttonRadius;
  final double chipRadius;
  final Locale defaultLocale;
  final List<Locale> supportedLocales;

  @override
  List<Object?> get props => [
        flavor,
        partnerId,
        appName,
        tagline,
        badgeCode,
        apiBaseUrl,
        palette,
        displayFontFamily,
        bodyFontFamily,
        cardRadius,
        buttonRadius,
        chipRadius,
        defaultLocale,
        supportedLocales,
      ];
}
