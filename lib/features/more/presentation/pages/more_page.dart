import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/session/app_session_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/home_formatters.dart';
import '../../../menu/presentation/cubit/menu_cubit.dart';
import '../../domain/entities/more_overview.dart';
import '../cubit/more_cubit.dart';
import '../cubit/more_state.dart';
import '../widgets/app_language_bottom_sheet.dart';
import '../widgets/app_theme_bottom_sheet.dart';
import '../widgets/more_formatters.dart';
import '../widgets/more_info_sheet.dart';
import '../widgets/more_menu_row.dart';

/// White-label `05 · More` screen supporting Logged In (`05A`), Guest (`05B`),
/// and App Language sheet (`05E`).
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MoreCubit>.value(
      value: sl<MoreCubit>(),
      child: const _MoreView(),
    );
  }
}

class _MoreView extends StatefulWidget {
  const _MoreView();

  @override
  State<_MoreView> createState() => _MoreViewState();
}

class _MoreViewState extends State<_MoreView> {
  @override
  void initState() {
    super.initState();
    final cubit = sl<MoreCubit>();
    if (cubit.state.status == MoreLoadStatus.initial) {
      cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = sl<AppConfig>();
    final colors = context.colors;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sessionState = context.watch<AppSessionCubit>().state;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<MoreCubit, MoreState>(
            builder: (context, state) {
              return RefreshIndicator(
                color: colors.primary,
                backgroundColor: colors.surface,
                onRefresh: () => context.read<MoreCubit>().refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.moreTitle,
                            style: textTheme.displayMedium?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.onSurface.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              state.overview?.appVersion ?? 'v1.0.0',
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0,
                                color: colors.onSurface.withValues(alpha: 0.58),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildBody(
                        context,
                        config: config,
                        state: state,
                        isAuthenticated: sessionState.isAuthenticated,
                        activeLocale: sessionState.locale,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AppConfig config,
    required MoreState state,
    required bool isAuthenticated,
    required Locale activeLocale,
  }) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final overview = state.overview;

    if (overview == null &&
        (state.status == MoreLoadStatus.initial ||
            state.status == MoreLoadStatus.loading)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
      );
    }

    if (overview == null && state.status == MoreLoadStatus.failure) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: radii.cardBorderRadius,
          border: Border.all(color: colors.border),
        ),
        child: Column(
          children: [
            Text(
              state.failure?.message ?? l10n.unableToLoadSettings,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => context.read<MoreCubit>().load(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: radii.buttonBorderRadius,
                ),
                child: Text(
                  l10n.retry,
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (overview == null) return const SizedBox.shrink();

    final rows = _buildMenuRows(
      context,
      config: config,
      overview: overview,
      state: state,
      isAuthenticated: isAuthenticated,
      activeLocale: activeLocale,
      themeMode: context.read<AppSessionCubit>().state.themeMode,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isAuthenticated)
          _AuthenticatedIdentityHeader(
            fullName: overview.profile.fullName,
            phoneNumber: overview.profile.phoneNumber,
            bonusPoints: overview.profile.bonusPoints,
            onTap: () => context.push(AppRoutes.profile),
          )
        else
          _GuestIdentityHeader(
            onSignInTap: () => context.push(AppRoutes.authPhone),
          ),
        const SizedBox(height: 12),
        Divider(
          height: 1,
          color: colors.onSurface.withValues(alpha: 0.12),
        ),
        ...List.generate(rows.length, (index) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              rows[index],
              if (index < rows.length - 1)
                Divider(
                  height: 1,
                  color: colors.onSurface.withValues(alpha: 0.08),
                ),
            ],
          );
        }),
        if (isAuthenticated) ...[
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () => context.read<AppSessionCubit>().signOut(),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  l10n.signOut,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.statusDanger,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildMenuRows(
    BuildContext context, {
    required AppConfig config,
    required MoreOverview overview,
    required MoreState state,
    required bool isAuthenticated,
    required Locale activeLocale,
    required ThemeMode themeMode,
  }) {
    final l10n = context.l10n;
    final selectedMethod = state.selectedPaymentMethod;
    return [
      if (isAuthenticated) ...[
        MoreMenuRow(
          icon: Icons.person_outline_rounded,
          title: l10n.profileDetails,
          onTap: () => context.push(AppRoutes.profile),
        ),
        MoreMenuRow(
          icon: Icons.credit_card_outlined,
          title: l10n.paymentMethods,
          trailingLabel: selectedMethod != null
              ? l10n.paymentMethodTitle(selectedMethod)
              : null,
          onTap: () => context.push(AppRoutes.paymentMethods),
        ),
      ],
      MoreMenuRow(
        icon: Icons.location_on_outlined,
        title: l10n.branchesAndHours,
        trailingLabel: l10n.branchCountLabel(overview.branchCount),
        onTap: () {
          sl<MenuCubit>().showBranchPicker();
          context.go(AppRoutes.menu);
        },
      ),
      MoreMenuRow(
        icon: Icons.language_rounded,
        title: l10n.language,
        trailingLabel: l10n.localeDisplayName(activeLocale),
        onTap: () => AppLanguageBottomSheet.show(context, config: config),
      ),
      MoreMenuRow(
        icon: Icons.contrast_rounded,
        title: l10n.appearance,
        trailingLabel: l10n.themeModeDisplayName(themeMode),
        onTap: () => AppThemeBottomSheet.show(context),
      ),
      MoreMenuRow(
        icon: Icons.notifications_none_rounded,
        title: l10n.notifications,
        onTap: () => context
            .read<MoreCubit>()
            .toggleNotifications(!overview.notificationsEnabled),
        trailing: MoreNotificationsSwitch(
          value: overview.notificationsEnabled,
          onChanged: (enabled) =>
              context.read<MoreCubit>().toggleNotifications(enabled),
        ),
      ),
      MoreMenuRow(
        icon: Icons.help_outline_rounded,
        title: l10n.helpAndSupport,
        onTap: () => MoreInfoSheet.showSupport(
          context,
          config: config,
          overview: overview,
        ),
      ),
      MoreMenuRow(
        icon: Icons.info_outline_rounded,
        title: l10n.aboutPartner(config.appName),
        onTap: () => MoreInfoSheet.showAbout(
          context,
          config: config,
          overview: overview,
        ),
      ),
      MoreMenuRow(
        icon: Icons.description_outlined,
        title: l10n.termsAndPrivacy,
        onTap: () => MoreInfoSheet.showLegal(context, config: config),
      ),
    ];
  }
}

class _AuthenticatedIdentityHeader extends StatelessWidget {
  const _AuthenticatedIdentityHeader({
    required this.fullName,
    required this.phoneNumber,
    required this.bonusPoints,
    required this.onTap,
  });

  final String fullName;
  final String phoneNumber;
  final int bonusPoints;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      formatInitials(fullName),
                      style: textTheme.displaySmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          phoneNumber,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: colors.onSurface.withValues(alpha: 0.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                context.l10n.pointsLabel(formatPoints(bonusPoints)),
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                  color: colors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestIdentityHeader extends StatelessWidget {
  const _GuestIdentityHeader({required this.onSignInTap});

  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.guestAccountTitle,
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.guestAccountSubtitle,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: colors.onSurface.withValues(alpha: 0.62),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onSignInTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: radii.buttonBorderRadius,
              ),
              child: Text(
                l10n.signIn,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
