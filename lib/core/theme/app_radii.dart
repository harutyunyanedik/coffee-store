import 'dart:ui';

import 'package:flutter/material.dart';

/// ThemeExtension holding unified corner radii tokens.
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii({
    required this.card,
    required this.button,
    required this.chip,
  });

  static const AppRadii standard = AppRadii(
    card: 16,
    button: 999,
    chip: 999,
  );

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
