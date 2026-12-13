import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Three pulsing footer dots (33 x 7px) transitioning between muted onSurface
/// and partner primary color.
class SplashPulseDots extends StatelessWidget {
  const SplashPulseDots({
    required this.phase,
    super.key,
  });

  final double phase;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final inactiveColor = colors.onSurface.withValues(alpha: 0.24);

    return SizedBox(
      width: 33,
      height: 7,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(3, (index) {
          final wave =
              0.5 + 0.5 * math.sin(2 * math.pi * ((phase - index * 0.22) % 1.0));
          final size = 6.0 + (1.0 * wave);
          final color = Color.lerp(inactiveColor, colors.primary, wave) ??
              colors.primary;

          return SizedBox(
            width: 7,
            height: 7,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
