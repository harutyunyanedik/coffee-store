import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/branch_entity.dart';

/// Formats integer bonus points with thousands separators (e.g. 1450 -> 1,450).
String formatPoints(int value) {
  final raw = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    final remaining = raw.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(raw[i]);
  }
  return value < 0 ? '-${buffer.toString()}' : buffer.toString();
}

/// Maps [BranchAvailability] to the platform status indicator color.
Color availabilityDotColor(BranchAvailability availability) {
  return switch (availability) {
    BranchAvailability.open => AppColors.statusSuccess,
    BranchAvailability.closingSoon => AppColors.statusWarning,
    BranchAvailability.closed => AppColors.statusDanger,
  };
}
