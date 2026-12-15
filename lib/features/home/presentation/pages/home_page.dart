import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/session/app_session_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../menu/presentation/cubit/menu_cubit.dart';
import '../../domain/entities/active_order_summary.dart';
import '../../domain/entities/branch_entity.dart';
import '../../domain/entities/home_overview.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/active_order_card.dart';
import '../widgets/guest_bonus_card.dart';
import '../widgets/home_top_header.dart';
import '../widgets/loyalty_bonus_card.dart';
import '../widgets/loyalty_qr_bottom_sheet.dart';
import '../widgets/nearby_branches_section.dart';
import '../widgets/single_branch_card.dart';

/// White-label `01 · Home` screen supporting Multi-Branch (`01A`),
/// Single-Branch (`01B`), Guest (`01C`), QR Bottom Sheet (`01D`), and
/// Active Order banners (`01E`–`01G`).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeCubit>(
      create: (_) => sl<HomeCubit>()..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final config = sl<AppConfig>();
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAuthenticated =
        context.watch<AppSessionCubit>().state.isAuthenticated;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              return RefreshIndicator(
                color: colors.primary,
                backgroundColor: colors.surface,
                onRefresh: () => context.read<HomeCubit>().refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeTopHeader(
                        config: config,
                        isAuthenticated: isAuthenticated,
                        unreadNotificationsCount:
                            state.overview?.unreadNotificationsCount ?? 0,
                        onNotificationTap: () => _showSnack(
                          context,
                          'Notifications are up to date.',
                        ),
                        onSignInTap: () => context.push(AppRoutes.authPhone),
                      ),
                      const SizedBox(height: 16),
                      _buildBody(
                        context,
                        config: config,
                        state: state,
                        isAuthenticated: isAuthenticated,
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
    required HomeState state,
    required bool isAuthenticated,
  }) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final overview = state.overview;

    if (overview == null &&
        (state.status == HomeLoadStatus.initial ||
            state.status == HomeLoadStatus.loading)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
      );
    }

    if (overview == null && state.status == HomeLoadStatus.failure) {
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
              state.failure?.message ?? context.l10n.unableToLoadHome,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => context.read<HomeCubit>().load(),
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
                  context.l10n.retry,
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

    return _LoadedHomeContent(
      config: config,
      overview: overview,
      isAuthenticated: isAuthenticated,
      onOpenQr: () => LoyaltyQrBottomSheet.show(
        context,
        config: config,
        loyalty: overview.loyalty,
      ),
      onSignIn: () => context.push(AppRoutes.authPhone),
      onActiveOrderTap: (order) {
        if (order.status == ActiveOrderStatus.ready) {
          LoyaltyQrBottomSheet.show(
            context,
            config: config,
            loyalty: overview.loyalty,
          );
        } else {
          context.go(AppRoutes.orders);
        }
      },
      onOpenMenu: () {
        if (!overview.isSingleBranch) {
          sl<MenuCubit>().showBranchPicker();
        }
        context.go(AppRoutes.menu);
      },
      onBranchTap: (branch) {
        sl<MenuCubit>().selectBranchById(branch.id);
        context.go(AppRoutes.menu);
      },
      onDirectionsTap: (branch) =>
          _showSnack(context, 'Directions to ${branch.address}'),
    );
  }

  void _showSnack(BuildContext context, String message) {
    final colors = context.colors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: colors.textPrimary),
          ),
          backgroundColor: colors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _LoadedHomeContent extends StatelessWidget {
  const _LoadedHomeContent({
    required this.config,
    required this.overview,
    required this.isAuthenticated,
    required this.onOpenQr,
    required this.onSignIn,
    required this.onActiveOrderTap,
    required this.onOpenMenu,
    required this.onBranchTap,
    required this.onDirectionsTap,
  });

  final AppConfig config;
  final HomeOverview overview;
  final bool isAuthenticated;
  final VoidCallback onOpenQr;
  final VoidCallback onSignIn;
  final ValueChanged<ActiveOrderSummary> onActiveOrderTap;
  final VoidCallback onOpenMenu;
  final ValueChanged<BranchEntity> onBranchTap;
  final ValueChanged<BranchEntity> onDirectionsTap;

  @override
  Widget build(BuildContext context) {
    final activeOrder = overview.activeOrder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isAuthenticated && activeOrder != null) ...[
          ActiveOrderCard(
            order: activeOrder,
            onTap: () => onActiveOrderTap(activeOrder),
          ),
          const SizedBox(height: 16),
        ],
        if (isAuthenticated)
          LoyaltyBonusCard(
            loyalty: overview.loyalty,
            onOpenQrTap: onOpenQr,
          )
        else
          GuestBonusCard(
            config: config,
            loyalty: overview.loyalty,
            onSignInTap: onSignIn,
          ),
        const SizedBox(height: 16),
        if (overview.isSingleBranch)
          SingleBranchCard(
            branch: overview.branches.first,
            onOpenMenuTap: onOpenMenu,
            onDirectionsTap: () => onDirectionsTap(overview.branches.first),
          )
        else
          NearbyBranchesSection(
            branches: overview.branches,
            totalBranchCount: overview.totalBranchCount,
            onSeeAllTap: onOpenMenu,
            onBranchTap: onBranchTap,
          ),
      ],
    );
  }
}
