import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Immutable 6-base-color palette owned by a single white-label partner.
///
/// All secondary shades (borders, hints, disabled states, translucent bars,
/// and subtle fills) are derived strictly via opacity in `AppColors`.
class PartnerPalette extends Equatable {
  const PartnerPalette({
    required this.primary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.onPrimary,
  });

  final Color primary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color onSurface;
  final Color onPrimary;

  /// Single fixed brightness inferred from the partner's background color.
  Brightness get brightness => ThemeData.estimateBrightnessForColor(background);

  @override
  List<Object?> get props => [
        primary,
        accent,
        background,
        surface,
        onSurface,
        onPrimary,
      ];
}
