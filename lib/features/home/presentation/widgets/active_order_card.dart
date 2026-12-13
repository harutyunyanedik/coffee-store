import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/active_order_summary.dart';

/// Live active-order banner matching `01E` (New), `01F` (Processing), and `01G` (Ready).
class ActiveOrderCard extends StatelessWidget {
  const ActiveOrderCard({
    required this.order,
    required this.onTap,
    super.key,
  });

  final ActiveOrderSummary order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final spec = _StatusSpec.fromStatus(order.status, colors);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: spec.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: spec.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.coffee_rounded,
                    size: 18,
                    color: spec.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        spec.title,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.branchName} · ${order.itemCount} items · ${order.orderNumber}',
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: spec.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: spec.accent.withValues(alpha: 0.44),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: spec.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        spec.pillLabel,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: spec.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(3, (index) {
                final filled = index < spec.filledSegments;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index < 2 ? 6 : 0),
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: filled
                            ? spec.accent
                            : colors.onSurface.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    order.statusDetail,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  spec.ctaLabel,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusSpec {
  const _StatusSpec({
    required this.accent,
    required this.cardBorder,
    required this.filledSegments,
    required this.title,
    required this.pillLabel,
    required this.ctaLabel,
  });

  factory _StatusSpec.fromStatus(ActiveOrderStatus status, AppColors colors) {
    return switch (status) {
      ActiveOrderStatus.received => _StatusSpec(
          accent: colors.primary,
          cardBorder: colors.border,
          filledSegments: 1,
          title: 'Order Received',
          pillLabel: 'NEW',
          ctaLabel: 'View Order →',
        ),
      ActiveOrderStatus.processing => _StatusSpec(
          accent: AppColors.statusWarning,
          cardBorder: colors.border,
          filledSegments: 2,
          title: 'Preparing Your Coffee',
          pillLabel: 'PROCESSING',
          ctaLabel: 'Track Live →',
        ),
      ActiveOrderStatus.ready => _StatusSpec(
          accent: AppColors.statusSuccess,
          cardBorder: AppColors.statusSuccess.withValues(alpha: 0.50),
          filledSegments: 3,
          title: 'Ready for Pickup!',
          pillLabel: 'READY',
          ctaLabel: 'Show Code →',
        ),
    };
  }

  final Color accent;
  final Color cardBorder;
  final int filledSegments;
  final String title;
  final String pillLabel;
  final String ctaLabel;
}
