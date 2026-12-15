import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/app_session_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import 'radio_check_circle.dart';

/// App Language bottom sheet matching Figma `05E · App Language (Sheet)`.
class AppLanguageBottomSheet extends StatelessWidget {
  const AppLanguageBottomSheet({
    required this.config,
    super.key,
  });

  final AppConfig config;

  static Future<void> show(
    BuildContext context, {
    required AppConfig config,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => AppLanguageBottomSheet(config: config),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final activeLocale = context.watch<AppSessionCubit>().state.locale;
    final locales = config.supportedLocales;

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: colors.onSurface.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: colors.onSurface.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.appLanguageTitle,
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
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
            const SizedBox(height: 8),
            ...List.generate(locales.length, (index) {
              final locale = locales[index];
              final isSelected =
                  locale.languageCode == activeLocale.languageCode;
              final code = locale.languageCode.toUpperCase();

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      context.read<AppSessionCubit>().setLocale(locale);
                      Navigator.of(context).pop();
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.primary.withValues(alpha: 0.18)
                                      : colors.onSurface.withValues(
                                          alpha: 0.07,
                                        ),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  code,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0,
                                    color: isSelected
                                        ? colors.primary
                                        : colors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.localeDisplayName(locale),
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.localeSubtitle(locale),
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: colors.onSurface.withValues(
                                        alpha: 0.60,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          RadioCheckCircle(isSelected: isSelected),
                        ],
                      ),
                    ),
                  ),
                  if (index < locales.length - 1)
                    Divider(
                      height: 1,
                      color: colors.onSurface.withValues(alpha: 0.10),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
