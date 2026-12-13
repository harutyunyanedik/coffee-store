import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/checkout_options.dart';
import 'menu_formatters.dart';

/// Success confirmation popup matching Figma `02H · Order Confirmed (Popup)`.
class OrderConfirmedDialog extends StatelessWidget {
  const OrderConfirmedDialog({
    required this.receipt,
    super.key,
  });

  final PlacedOrderReceipt receipt;

  static Future<bool?> show(
    BuildContext context, {
    required PlacedOrderReceipt receipt,
  }) {
    final colors = context.colors;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: colors.background.withValues(alpha: 0.74),
      builder: (_) => OrderConfirmedDialog(receipt: receipt),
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
                  color: AppColors.statusSuccess.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.statusSuccess.withValues(alpha: 0.36),
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.check_rounded,
                  size: 28,
                  color: AppColors.statusSuccess,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.statusSuccess.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.statusSuccess.withValues(alpha: 0.36),
                  ),
                ),
                child: Text(
                  'ORDER CONFIRMED',
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.63,
                    color: AppColors.statusSuccess,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Order ${receipt.orderNumber}',
                textAlign: TextAlign.center,
                style: textTheme.displaySmall?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${receipt.branchName} barista started preparing your drinks.',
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
                    _ReceiptRow(
                      label: 'Pickup',
                      value: receipt.pickupSummary,
                    ),
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Paid (${receipt.paymentLabel})',
                      value: formatCurrency(receipt.totalPaid),
                      valueColor: colors.primary,
                    ),
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Bonuses earned',
                      value: '+${receipt.bonusesEarned} pts',
                      valueColor: AppColors.statusSuccess,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(true),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 46,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: radii.buttonBorderRadius,
                  ),
                  child: Text(
                    'Track Order →',
                    style: textTheme.labelLarge?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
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
        Text(
          value,
          style: textTheme.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: valueColor ?? colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
