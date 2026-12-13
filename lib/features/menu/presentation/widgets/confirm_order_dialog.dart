import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'menu_formatters.dart';

/// Order verification modal matching Figma `02G · Confirm Order (Popup)`.
class ConfirmOrderDialog extends StatelessWidget {
  const ConfirmOrderDialog({
    required this.branchName,
    required this.pickupSummary,
    required this.bonusesUsed,
    required this.bonusDiscount,
    required this.paymentTitle,
    required this.total,
    super.key,
  });

  final String branchName;
  final String pickupSummary;
  final int bonusesUsed;
  final double bonusDiscount;
  final String paymentTitle;
  final double total;

  static Future<bool?> show(
    BuildContext context, {
    required String branchName,
    required String pickupSummary,
    required int bonusesUsed,
    required double bonusDiscount,
    required String paymentTitle,
    required double total,
  }) {
    final colors = context.colors;

    return showDialog<bool>(
      context: context,
      barrierColor: colors.background.withValues(alpha: 0.74),
      builder: (_) => ConfirmOrderDialog(
        branchName: branchName,
        pickupSummary: pickupSummary,
        bonusesUsed: bonusesUsed,
        bonusDiscount: bonusDiscount,
        paymentTitle: paymentTitle,
        total: total,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.65],
              colors: [
                colors.onSurface.withValues(alpha: 0.08),
                colors.onSurface.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.34),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.coffee_rounded,
                  size: 26,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  'CONFIRM ORDER',
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.63,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Send Order to Barista?',
                textAlign: TextAlign.center,
                style: textTheme.displaySmall?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 25 / 20,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Preparation begins immediately once confirmed and cannot be edited.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  height: 17 / 12,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.subtleFill,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Pickup',
                      value: '$branchName ($pickupSummary)',
                    ),
                    if (bonusesUsed > 0) ...[
                      const SizedBox(height: 8),
                      _SummaryRow(
                        label: 'Bonuses used',
                        value:
                            '$bonusesUsed pts (${formatSignedCurrency(-bonusDiscount)})',
                      ),
                    ],
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: 'Total ($paymentTitle)',
                      value: formatCurrency(total),
                      valueColor: colors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(false),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.subtleFill,
                          borderRadius: radii.buttonBorderRadius,
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          'Cancel',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(true),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: radii.buttonBorderRadius,
                        ),
                        child: Text(
                          'Confirm & Pay',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: textTheme.labelMedium?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor ?? colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
