import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/loyalty_summary.dart';
import 'home_formatters.dart';

/// Loyalty QR bottom sheet matching `01D · Home — QR Bottom Sheet`.
class LoyaltyQrBottomSheet extends StatelessWidget {
  const LoyaltyQrBottomSheet({
    required this.config,
    required this.loyalty,
    super.key,
  });

  final AppConfig config;
  final LoyaltySummary loyalty;

  static Future<void> show(
    BuildContext context, {
    required AppConfig config,
    required LoyaltySummary loyalty,
  }) {
    final colors = context.colors;

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: colors.background.withValues(alpha: 0.68),
      builder: (_) => LoyaltyQrBottomSheet(
        config: config,
        loyalty: loyalty,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qrCardBackground = isDark ? colors.onSurface : colors.surface;
    final qrModuleColor = isDark ? colors.background : colors.onSurface;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.98),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: colors.border),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.40],
              colors: [
                colors.onSurface.withValues(alpha: 0.06),
                colors.onSurface.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.onSurface.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                config.badgeCode,
                                style: textTheme.displaySmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onPrimary,
                                  height: 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.yourBonusQr,
                              style: textTheme.displaySmall?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 24 / 20,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.showToBarista,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: colors.onSurface.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.border),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: 228,
                  height: 228,
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    color: qrCardBackground,
                    borderRadius: BorderRadius.circular(22),
                    border: isDark ? null : Border.all(color: colors.border),
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.14),
                        blurRadius: 32,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(189, 189),
                        painter: _QrMatrixPainter(
                          payload: loyalty.qrPayload,
                          moduleColor: qrModuleColor,
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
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
                          config.badgeCode,
                          style: textTheme.displaySmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: colors.onPrimary,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.subtleFill,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.pointsLabel(formatPoints(loyalty.points)),
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.availableBalance,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Text(
                              l10n.cashbackBadge(loyalty.cashbackPercent),
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                                color: colors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID · ${loyalty.memberId}',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.wb_sunny_outlined,
                      size: 13,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.qrBrightnessHint,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: colors.onSurface.withValues(alpha: 0.52),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

    var seed = payload.codeUnits.fold<int>(17, (acc, c) => (acc * 31 + c) & 0x7fffffff);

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
            Rect.fromLTWH((startX + x) * cell, (startY + y) * cell, cell, cell),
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
