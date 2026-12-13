import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Formats a USD price value to 2 decimals (e.g. 3.9 -> `$3.90`).
String formatCurrency(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

/// Formats a modifier delta (e.g. `Included`, `+$0.60`, `−$0.40`).
String formatSignedCurrency(double delta) {
  if (delta.abs() < 0.005) return 'Included';
  if (delta < 0) return '−\$${delta.abs().toStringAsFixed(2)}';
  return '+\$${delta.toStringAsFixed(2)}';
}

/// Shared primary-tinted `−  qty  +` pill stepper reused across Menu, Detail, and Checkout.
class QuantityStepperPill extends StatelessWidget {
  const QuantityStepperPill({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.compact = true,
    this.neutralStyle = false,
    super.key,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool compact;
  final bool neutralStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final bgColor = neutralStyle ? colors.subtleFill : colors.primarySoft;
    final borderColor = neutralStyle
        ? colors.border
        : colors.primary.withValues(alpha: 0.35);

    return Container(
      height: compact ? null : 46,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 4 : 0,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrement,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                '−',
                style: textTheme.labelLarge?.copyWith(
                  fontSize: compact ? 13 : 16,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ),
          ),
          SizedBox(width: compact ? 8 : 12),
          Text(
            '$quantity',
            style: textTheme.labelMedium?.copyWith(
              fontSize: compact ? 12 : 14,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(width: compact ? 8 : 12),
          GestureDetector(
            onTap: onIncrement,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                '+',
                style: textTheme.labelLarge?.copyWith(
                  fontSize: compact ? 13 : 16,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
