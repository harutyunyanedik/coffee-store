import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/loyalty_summary.dart';

/// Guest-mode bonus card prompting sign-in (`01C · Home (Guest)`).
class GuestBonusCard extends StatelessWidget {
  const GuestBonusCard({
    required this.config,
    required this.loyalty,
    required this.onSignInTap,
    super.key,
  });

  final AppConfig config;
  final LoyaltySummary loyalty;
  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.primary.withValues(alpha: 0.28)),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: const [0.0, 0.45],
          colors: [
            colors.primary.withValues(alpha: 0.14),
            colors.primary.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.partnerBonusesLabel(config.appName),
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.88,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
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
                  l10n.cashbackBadge(loyalty.cashbackPercent),
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            l10n.earnBonusesTitle,
            style: textTheme.displaySmall?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              height: 26 / 21,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.earnBonusesSubtitle,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12,
              height: 17 / 12,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 11),
          Divider(color: colors.divider, height: 1),
          const SizedBox(height: 11),
          GestureDetector(
            onTap: onSignInTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 44,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: radii.buttonBorderRadius,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.signInOrJoin,
                    style: textTheme.labelLarge?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: colors.onPrimary,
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
