import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/loyalty_summary.dart';

/// Animated 228x228 QR scan frame matching Figma `88:680` and Motion Spec
/// `88:713` (2400ms looping scan beam + corner bracket pulse).
class AnimatedQrFrame extends StatefulWidget {
  const AnimatedQrFrame({
    required this.config,
    required this.loyalty,
    super.key,
  });

  final AppConfig config;
  final LoyaltySummary loyalty;

  @override
  State<AnimatedQrFrame> createState() => _AnimatedQrFrameState();
}

class _AnimatedQrFrameState extends State<AnimatedQrFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _beamAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _beamAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = 0.25;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qrCardBackground = isDark ? colors.onSurface : colors.surface;
    final qrModuleColor = isDark ? colors.background : colors.onSurface;

    return SizedBox(
      width: 228,
      height: 228,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 184,
            height: 184,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.24),
                  colors.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _beamAnimation,
            builder: (context, child) {
              // Corner Pulse: opacity smoothly breathes between 0.72 and 1.0.
              final bracketOpacity = 0.72 + (0.28 * _beamAnimation.value);
              return CustomPaint(
                size: const Size(228, 228),
                painter: _CornerBracketsPainter(
                  color: colors.primary.withValues(alpha: bracketOpacity),
                ),
              );
            },
          ),
          Container(
            width: 196,
            height: 196,
            decoration: BoxDecoration(
              color: qrCardBackground,
              borderRadius: BorderRadius.circular(20),
              border: isDark ? null : Border.all(color: colors.border),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: CustomPaint(
                      size: const Size(164, 164),
                      painter: _QrMatrixPainter(
                        payload: widget.loyalty.qrPayload,
                        moduleColor: qrModuleColor,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: qrCardBackground,
                        width: 3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.config.badgeCode,
                      style: textTheme.displaySmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimary,
                        height: 1,
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _beamAnimation,
                    builder: (context, child) {
                      final movingUp =
                          _controller.status == AnimationStatus.reverse;
                      final laserY = 14.0 + (_beamAnimation.value * 165.0);
                      final trailTop = movingUp ? laserY + 3.0 : laserY - 22.0;

                      return Stack(
                        children: [
                          Positioned(
                            left: 8,
                            right: 8,
                            top: trailTop,
                            child: IgnorePointer(
                              child: Container(
                                height: 22,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  gradient: LinearGradient(
                                    begin: movingUp
                                        ? Alignment.topCenter
                                        : Alignment.bottomCenter,
                                    end: movingUp
                                        ? Alignment.bottomCenter
                                        : Alignment.topCenter,
                                    colors: [
                                      colors.primary.withValues(alpha: 0.28),
                                      colors.primary.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 8,
                            right: 8,
                            top: laserY,
                            child: IgnorePointer(
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          colors.primary.withValues(alpha: 0.7),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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

class _CornerBracketsPainter extends CustomPainter {
  const _CornerBracketsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const leg = 26.0;
    const radius = 10.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Top-left
    final tl = Path()
      ..moveTo(1.75, leg)
      ..lineTo(1.75, radius + 1.75)
      ..quadraticBezierTo(1.75, 1.75, radius + 1.75, 1.75)
      ..lineTo(leg, 1.75);
    canvas.drawPath(tl, paint);

    // Top-right
    final tr = Path()
      ..moveTo(w - leg, 1.75)
      ..lineTo(w - radius - 1.75, 1.75)
      ..quadraticBezierTo(w - 1.75, 1.75, w - 1.75, radius + 1.75)
      ..lineTo(w - 1.75, leg);
    canvas.drawPath(tr, paint);

    // Bottom-left
    final bl = Path()
      ..moveTo(1.75, h - leg)
      ..lineTo(1.75, h - radius - 1.75)
      ..quadraticBezierTo(1.75, h - 1.75, radius + 1.75, h - 1.75)
      ..lineTo(leg, h - 1.75);
    canvas.drawPath(bl, paint);

    // Bottom-right
    final br = Path()
      ..moveTo(w - leg, h - 1.75)
      ..lineTo(w - radius - 1.75, h - 1.75)
      ..quadraticBezierTo(w - 1.75, h - 1.75, w - 1.75, h - radius - 1.75)
      ..lineTo(w - 1.75, h - leg);
    canvas.drawPath(br, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Deterministic 21x21 QR matrix painter seeded from the member QR payload.
class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter({
    required this.payload,
    required this.moduleColor,
  });

  final String payload;
  final Color moduleColor;

  static const int _gridSize = 21;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _gridSize;
    final paint = Paint()..color = moduleColor;

    _drawFinder(canvas, paint, cell, 0, 0);
    _drawFinder(canvas, paint, cell, _gridSize - 7, 0);
    _drawFinder(canvas, paint, cell, 0, _gridSize - 7);

    var seed = payload.codeUnits
        .fold<int>(17, (acc, c) => (acc * 31 + c) & 0x7fffffff);

    for (var y = 0; y < _gridSize; y++) {
      for (var x = 0; x < _gridSize; x++) {
        if (_isReserved(x, y)) continue;
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        if ((seed >> 16) & 1 == 1) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell, cell),
            paint,
          );
        }
      }
    }
  }

  void _drawFinder(
    Canvas canvas,
    Paint paint,
    double cell,
    int startX,
    int startY,
  ) {
    for (var y = 0; y < 7; y++) {
      for (var x = 0; x < 7; x++) {
        final isOuter = x == 0 || x == 6 || y == 0 || y == 6;
        final isInner = x >= 2 && x <= 4 && y >= 2 && y <= 4;
        if (isOuter || isInner) {
          canvas.drawRect(
            Rect.fromLTWH(
              (startX + x) * cell,
              (startY + y) * cell,
              cell,
              cell,
            ),
            paint,
          );
        }
      }
    }
  }

  bool _isReserved(int x, int y) {
    final topLeft = x < 8 && y < 8;
    final topRight = x >= _gridSize - 8 && y < 8;
    final bottomLeft = x < 8 && y >= _gridSize - 8;
    final centerBadge = x >= 8 && x <= 12 && y >= 8 && y <= 12;
    return topLeft || topRight || bottomLeft || centerBadge;
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) {
    return oldDelegate.payload != payload ||
        oldDelegate.moduleColor != moduleColor;
  }
}
