import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';

/// Top brand header matching `01A`/`01C`: partner emblem + name on left,
/// notification button (authenticated) or Sign in pill (guest) on right.
class HomeTopHeader extends StatelessWidget {
  const HomeTopHeader({
    required this.config,
    required this.isAuthenticated,
    required this.unreadNotificationsCount,
    required this.onNotificationTap,
    required this.onSignInTap,
    super.key,
  });

  final AppConfig config;
  final bool isAuthenticated;
  final int unreadNotificationsCount;
  final VoidCallback onNotificationTap;
  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  config.badgeCode,
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.onPrimary,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  config.appName,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isAuthenticated)
          GestureDetector(
            onTap: onNotificationTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.subtleFill,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 18,
                    color: colors.textPrimary,
                  ),
                  if (unreadNotificationsCount > 0)
                    Positioned(
                      top: 7,
                      right: 8,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          )
        else
          GestureDetector(
            onTap: onSignInTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
              decoration: BoxDecoration(
                color: colors.subtleFill,
                borderRadius: radii.chipBorderRadius,
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 14,
                    color: colors.textPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    context.l10n.homeSignIn,
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
