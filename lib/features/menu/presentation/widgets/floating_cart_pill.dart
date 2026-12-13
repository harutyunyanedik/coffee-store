import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'menu_formatters.dart';

/// Floating cart summary bar shown above the bottom tab bar on `02A` / `02C`.
class FloatingCartPill extends StatelessWidget {
  const FloatingCartPill({
    required this.itemCount,
    required this.subtotal,
    required this.onTap,
    this.pickupBranchShortName,
    super.key,
  });

  final int itemCount;
  final double subtotal;
  final VoidCallback onTap;
  final String? pickupBranchShortName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: radii.buttonBorderRadius,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$itemCount',
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'View Cart',
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 16 / 13.5,
                        color: colors.onPrimary,
                      ),
                    ),
                    if (pickupBranchShortName != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        'Pickup · $pickupBranchShortName',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                          height: 12 / 10.5,
                          fontWeight: FontWeight.w500,
                          color: colors.onPrimaryMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            Text(
              '${formatCurrency(subtotal)} →',
              style: textTheme.labelLarge?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: colors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
