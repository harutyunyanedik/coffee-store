import 'package:flutter/material.dart';

import '../../flavors/partner_config.dart';
import '../di/service_locator.dart';
import '../theme/app_theme.dart';

/// Minimal themed placeholder screen used during core architecture setup.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    required this.title,
    required this.routePath,
    super.key,
  });

  final String title;
  final String routePath;

  @override
  Widget build(BuildContext context) {
    final config = sl<PartnerConfig>();
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: radii.cardBorderRadius,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: radii.chipBorderRadius,
                  ),
                  child: Text(
                    '${config.badgeCode} · ${config.appName}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  routePath,
                  style: textTheme.bodySmall?.copyWith(color: colors.textHint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
