import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/more_overview.dart';

/// Partner-aware bottom sheet for Help & Support, About, and Terms & Privacy.
class MoreInfoSheet extends StatelessWidget {
  const MoreInfoSheet({
    required this.title,
    required this.rows,
    this.description,
    super.key,
  });

  final String title;
  final String? description;
  final List<({String label, String value})> rows;

  static Future<void> showSupport(
    BuildContext context, {
    required AppConfig config,
    required MoreOverview overview,
  }) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => MoreInfoSheet(
        title: l10n.helpAndSupport,
        description: l10n.supportDescription(config.appName),
        rows: [
          (label: l10n.emailLabel, value: overview.supportEmail),
          (label: l10n.phoneLabel, value: overview.supportPhone),
          (label: l10n.hoursLabel, value: l10n.supportHoursDefault),
        ],
      ),
    );
  }

  static Future<void> showAbout(
    BuildContext context, {
    required AppConfig config,
    required MoreOverview overview,
  }) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => MoreInfoSheet(
        title: l10n.aboutPartner(config.appName),
        description: l10n.aboutAppDescription,
        rows: [
          (label: l10n.roasteryLabel, value: config.tagline),
          (label: l10n.appVersionLabel, value: overview.appVersion),
        ],
      ),
    );
  }

  static Future<void> showLegal(
    BuildContext context, {
    required AppConfig config,
  }) {
    final l10n = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => MoreInfoSheet(
        title: l10n.termsAndPrivacy,
        description: l10n.legalDescription(config.appName),
        rows: [
          (label: l10n.termsOfServiceLabel, value: l10n.termsEffectiveValue),
          (
            label: l10n.privacyPolicyLabel,
            value: l10n.privacyComplianceValue,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: colors.onSurface.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.onSurface.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: textTheme.displaySmall?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.close_rounded,
                      size: 15,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (description != null) ...[
              const SizedBox(height: 10),
              Text(
                description!,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  height: 1.45,
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (rows.isNotEmpty) ...[
              const SizedBox(height: 14),
              ...List.generate(rows.length, (index) {
                final row = rows[index];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            row.label,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12.5,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              row.value,
                              textAlign: TextAlign.end,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < rows.length - 1)
                      Divider(
                        height: 1,
                        color: colors.onSurface.withValues(alpha: 0.08),
                      ),
                  ],
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
