import 'dart:ui';

import 'package:flutter/material.dart';

import '../../flavors/partner_config.dart';

/// ThemeExtension holding partner-specific corner radii.
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii({
    required this.card,
    required this.button,
    required this.chip,
  });

  factory AppRadii.fromConfig(PartnerConfig config) {
    return AppRadii(
      card: config.cardRadius,
      button: config.buttonRadius,
      chip: config.chipRadius,
    );
  }

  final double card;
  final double button;
  final double chip;

  BorderRadius get cardBorderRadius => BorderRadius.circular(card);
  BorderRadius get buttonBorderRadius => BorderRadius.circular(button);
  BorderRadius get chipBorderRadius => BorderRadius.circular(chip);

  @override
  AppRadii copyWith({
    double? card,
    double? button,
    double? chip,
  }) {
    return AppRadii(
      card: card ?? this.card,
      button: button ?? this.button,
      chip: chip ?? this.chip,
    );
  }

  @override
  AppRadii lerp(ThemeExtension<AppRadii>? other, double t) {
    if (other is! AppRadii) return this;
    return AppRadii(
      card: lerpDouble(card, other.card, t) ?? card,
      button: lerpDouble(button, other.button, t) ?? button,
      chip: lerpDouble(chip, other.chip, t) ?? chip,
    );
  }
}
