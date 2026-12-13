import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Animated centerpiece emblem matching Figma node 49:258:
/// ambient radial glow, sweeping brew progress arc + tip dot, inner glass
/// disc, and animated 3-wave steaming coffee cup.
class SplashBrewEmblem extends StatelessWidget {
  const SplashBrewEmblem({
    required this.sweepProgress,
    required this.steamPhase,
    super.key,
  });

  final double sweepProgress;
  final double steamPhase;

  static const double ringSize = 144;
  static const double discSize = 112;
  static const double glowSize = 240;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: ringSize,
      height: ringSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: (ringSize - glowSize) / 2,
            top: (ringSize - glowSize) / 2,
            width: glowSize,
            height: glowSize,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      colors.primary.withValues(alpha: 0.24),
                      colors.primary.withValues(alpha: 0.09),
                      colors.primary.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.48, 1.0],
                  ),
                ),
              ),
            ),
          ),
          CustomPaint(
            size: const Size(ringSize, ringSize),
            painter: _BrewRingPainter(
              sweepProgress: sweepProgress,
              primaryColor: colors.primary,
              trackColor: colors.onSurface.withValues(alpha: 0.14),
            ),
          ),
          Container(
            width: discSize,
            height: discSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface.withValues(alpha: 0.90),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.48),
                width: 1,
              ),
            ),
            child: ClipOval(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.65],
                          colors: [
                            colors.onSurface.withValues(alpha: 0.10),
                            colors.onSurface.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: const Size(discSize, discSize),
                    painter: _DiscInnerHighlightPainter(
                      highlightColor: colors.onSurface.withValues(alpha: 0.16),
                    ),
                  ),
                  CustomPaint(
                    size: const Size(58, 58),
                    painter: _SteamingCupPainter(
                      primaryColor: colors.primary,
                      onSurfaceColor: colors.onSurface,
                      steamPhase: steamPhase,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrewRingPainter extends CustomPainter {
  const _BrewRingPainter({
    required this.sweepProgress,
    required this.primaryColor,
    required this.trackColor,
  });

  final double sweepProgress;
  final Color primaryColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, radius, trackPaint);

    final clamped = sweepProgress.clamp(0.0, 1.0);
    if (clamped <= 0) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clamped;

    final arcPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    final tipAngle = startAngle + sweepAngle;
    final tipOffset = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );

    final tipGlowPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.65)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawCircle(tipOffset, 6.5, tipGlowPaint);

    final tipDotPaint = Paint()..color = primaryColor;
    canvas.drawCircle(tipOffset, 4.0, tipDotPaint);
  }

  @override
  bool shouldRepaint(covariant _BrewRingPainter oldDelegate) {
    return oldDelegate.sweepProgress != sweepProgress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _DiscInnerHighlightPainter extends CustomPainter {
  const _DiscInnerHighlightPainter({required this.highlightColor});

  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3);
    canvas.drawArc(rect, -math.pi * 0.85, math.pi * 0.70, false, paint);
  }

  @override
  bool shouldRepaint(covariant _DiscInnerHighlightPainter oldDelegate) {
    return oldDelegate.highlightColor != highlightColor;
  }
}

class _SteamingCupPainter extends CustomPainter {
  const _SteamingCupPainter({
    required this.primaryColor,
    required this.onSurfaceColor,
    required this.steamPhase,
  });

  final Color primaryColor;
  final Color onSurfaceColor;
  final double steamPhase;

  @override
  void paint(Canvas canvas, Size size) {
    // Scale normalized 58x58 coordinates cleanly if size differs.
    final sx = size.width / 58;
    final sy = size.height / 58;
    canvas.save();
    canvas.scale(sx, sy);

    // 1. 3 rising & looping steam waves bound to primary color.
    _drawSteamWave(canvas, baseX: 22.0, topY: 12.0, bottomY: 20.5, offset: 0.0);
    _drawSteamWave(canvas, baseX: 28.5, topY: 9.5, bottomY: 20.0, offset: 0.33);
    _drawSteamWave(canvas, baseX: 35.0, topY: 12.0, bottomY: 20.5, offset: 0.66);

    // 2. Coffee fill inside the cup body.
    final cupBodyPath = Path()
      ..moveTo(16.5, 25.5)
      ..lineTo(39.5, 25.5)
      ..lineTo(39.5, 34.5)
      ..cubicTo(39.5, 41.2, 34.6, 44.5, 28.0, 44.5)
      ..cubicTo(21.4, 44.5, 16.5, 41.2, 16.5, 34.5)
      ..close();

    final coffeeFillPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    canvas.drawPath(cupBodyPath, coffeeFillPaint);

    // 3. Crema accent band near top of liquid.
    final cremaPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(17.5, 28.0),
      const Offset(38.5, 28.0),
      cremaPaint,
    );

    // 4. Cup rim + U-shaped outline in onSurface.
    final outlinePaint = Paint()
      ..color = onSurfaceColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(cupBodyPath, outlinePaint);

    // 5. D-shaped handle on the right.
    final handlePath = Path()
      ..moveTo(39.5, 28.5)
      ..lineTo(42.5, 28.5)
      ..cubicTo(45.5, 28.5, 46.8, 30.8, 46.8, 33.2)
      ..cubicTo(46.8, 35.6, 45.5, 37.8, 42.5, 37.8)
      ..lineTo(39.5, 37.8);
    canvas.drawPath(handlePath, outlinePaint);

    // 6. Subtle saucer line below cup.
    final saucerPaint = Paint()
      ..color = onSurfaceColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(19.0, 48.5),
      const Offset(37.0, 48.5),
      saucerPaint,
    );

    canvas.restore();
  }

  void _drawSteamWave(
    Canvas canvas, {
    required double baseX,
    required double topY,
    required double bottomY,
    required double offset,
  }) {
    final t = (steamPhase + offset) % 1.0;
    final rise = -3.2 * t;
    final alpha = 0.25 + 0.75 * math.sin(math.pi * t);
    final midY = (topY + bottomY) / 2;

    final path = Path()
      ..moveTo(baseX - 0.6, bottomY + rise)
      ..cubicTo(
        baseX + 1.6,
        midY + 1.5 + rise,
        baseX - 1.8,
        midY - 1.5 + rise,
        baseX + 0.6,
        topY + rise,
      );

    final paint = Paint()
      ..color = primaryColor.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SteamingCupPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.onSurfaceColor != onSurfaceColor ||
        oldDelegate.steamPhase != steamPhase;
  }
}
