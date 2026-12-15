import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/home_formatters.dart';
import '../../domain/entities/checkout_options.dart';
import '../cubit/menu_cubit.dart';
import '../cubit/menu_state.dart';
import '../widgets/confirm_order_dialog.dart';
import '../widgets/menu_formatters.dart';
import '../widgets/order_confirmed_dialog.dart';

/// Full-screen checkout page matching `02E` (Bonuses On), `02F` (Bonuses Off),
/// `02G` (Confirm Order), and `02H` (Order Confirmed).
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MenuCubit>.value(
      value: sl<MenuCubit>(),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<MenuCubit, MenuState>(
            builder: (context, state) {
              final branch = state.selectedBranch;
              final isEmpty = branch == null || state.cartItems.isEmpty;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => context.pop(),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: colors.subtleFill,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: colors.border),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Your Order',
                              style: textTheme.displaySmall?.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        if (!isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Text(
                              '+${state.cashbackPointsEarned} pts cashback',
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
                  if (isEmpty)
                    Expanded(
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
                              Text(
                                context.l10n.emptyCartTitle,
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                context.l10n.emptyCartSubtitle,
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 16),
                              GestureDetector(
                                onTap: () => context.pop(),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: radii.buttonBorderRadius,
                                  ),
                                  child: Text(
                                    context.l10n.browseMenu,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colors.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else ...[
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PickupBranchCard(
                              branchName: branch.name,
                              addressLine:
                                  '${branch.address} · ${branch.distanceLabel}',
                              selectedTime: state.pickupTime,
                              onSelectTime: (option) =>
                                  context.read<MenuCubit>().setPickupTime(option),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ORDER ITEMS · ${state.totalItemCount}',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.66,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => context.pop(),
                                  behavior: HitTestBehavior.opaque,
                                  child: Text(
                                    '+ Add drink',
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...List.generate(state.cartItems.length, (index) {
                              final item = state.cartItems[index];
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index < state.cartItems.length - 1
                                      ? 8
                                      : 0,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    10,
                                    10,
                                    12,
                                    10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: radii.cardBorderRadius,
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.asset(
                                          item.drink.photoAssetPath,
                                          width: 56,
                                          height: 56,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.drink.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.displaySmall
                                                  ?.copyWith(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                height: 17 / 13.5,
                                                color: colors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.customizationSummary,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                fontSize: 11,
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              formatCurrency(item.lineTotal),
                                              style: textTheme.labelLarge
                                                  ?.copyWith(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: colors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      QuantityStepperPill(
                                        quantity: item.quantity,
                                        onDecrement: () => context
                                            .read<MenuCubit>()
                                            .updateCartItemQuantity(item.key, -1),
                                        onIncrement: () => context
                                            .read<MenuCubit>()
                                            .updateCartItemQuantity(item.key, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 14),
                            _BonusRedemptionCard(
                              state: state,
                              onToggle: (enabled) => context
                                  .read<MenuCubit>()
                                  .toggleBonuses(enabled),
                              onAdjustPoints: (delta) => context
                                  .read<MenuCubit>()
                                  .setRedeemedPoints(
                                    state.effectiveRedeemedPoints + delta,
                                  ),
                              onMaxTap: () =>
                                  context.read<MenuCubit>().applyMaxBonuses(),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'PAYMENT METHOD',
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.66,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(
                                PaymentMethodOption.values.length,
                                (index) {
                                  final option =
                                      PaymentMethodOption.values[index];
                                  final selected =
                                      option == state.paymentMethod;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: index <
                                                PaymentMethodOption
                                                        .values.length -
                                                    1
                                            ? 8
                                            : 0,
                                      ),
                                      child: GestureDetector(
                                        onTap: () => context
                                            .read<MenuCubit>()
                                            .setPaymentMethod(option),
                                        behavior: HitTestBehavior.opaque,
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? colors.primarySoft
                                                : colors.surface,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: selected
                                                  ? colors.primary
                                                  : colors.border,
                                              width: selected ? 1.2 : 1,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                option.title,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.labelMedium
                                                    ?.copyWith(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: selected
                                                      ? colors.primary
                                                      : colors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                option.subtitle,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                  fontSize: 10,
                                                  color: colors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _StickyCheckoutFooter(
                      state: state,
                      onPlaceOrder: () => _handlePlaceOrder(context, state),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handlePlaceOrder(BuildContext context, MenuState state) async {
    final branch = state.selectedBranch;
    if (branch == null || state.isPlacingOrder) return;

    final confirmed = await ConfirmOrderDialog.show(
      context,
      branchName: branch.name,
      pickupSummary: state.pickupTime.summaryLabel,
      bonusesUsed: state.effectiveRedeemedPoints,
      bonusDiscount: state.bonusDiscount,
      paymentTitle: state.paymentMethod.title,
      total: state.finalTotal,
    );

    if (confirmed != true || !context.mounted) return;

    final cubit = context.read<MenuCubit>();
    final result = await cubit.placeOrder();
    if (!context.mounted) return;

    await result.when(
      success: (receipt) async {
        final track = await OrderConfirmedDialog.show(
          context,
          receipt: receipt,
        );
        if (track == true && context.mounted) {
          context.go(AppRoutes.orders);
        }
      },
      failure: (failure) async {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
      },
    );
  }
}

class _PickupBranchCard extends StatelessWidget {
  const _PickupBranchCard({
    required this.branchName,
    required this.addressLine,
    required this.selectedTime,
    required this.onSelectTime,
  });

  final String branchName;
  final String addressLine;
  final PickupTimeOption selectedTime;
  final ValueChanged<PickupTimeOption> onSelectTime;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radii.cardBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PICKUP BRANCH',
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      branchName,
                      style: textTheme.displaySmall?.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      addressLine,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.statusSuccess.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Open',
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                    color: AppColors.statusSuccess,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(PickupTimeOption.values.length, (index) {
              final option = PickupTimeOption.values[index];
              final selected = option == selectedTime;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < PickupTimeOption.values.length - 1 ? 8 : 0,
                  ),
                  child: GestureDetector(
                    onTap: () => onSelectTime(option),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? colors.primarySoft
                            : colors.subtleFill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected ? colors.primary : colors.border,
                        ),
                      ),
                      child: Text(
                        option.chipLabel,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                          color: selected
                              ? colors.primary
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _BonusRedemptionCard extends StatelessWidget {
  const _BonusRedemptionCard({
    required this.state,
    required this.onToggle,
    required this.onAdjustPoints,
    required this.onMaxTap,
  });

  final MenuState state;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onAdjustPoints;
  final VoidCallback onMaxTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final enabled = state.useBonuses;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: enabled ? colors.primary.withValues(alpha: 0.10) : colors.surface,
        borderRadius: radii.cardBorderRadius,
        border: Border.all(
          color: enabled
              ? colors.primary.withValues(alpha: 0.34)
              : colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Use Bonus Points',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${formatPoints(state.availableBonusPoints)} pts',
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      enabled
                          ? '100 pts = \$1.00 · Max for order: ${formatPoints(state.maxRedeemablePoints)} pts'
                          : 'Toggle on to redeem bonus points',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onToggle,
                thumbColor: WidgetStateProperty.resolveWith((states) {
                  return states.contains(WidgetState.selected)
                      ? colors.onPrimary
                      : colors.textPrimary;
                }),
                trackColor: WidgetStateProperty.resolveWith((states) {
                  return states.contains(WidgetState.selected)
                      ? colors.primary
                      : colors.subtleFill;
                }),
                trackOutlineColor: WidgetStateProperty.all(colors.border),
              ),
            ],
          ),
          if (enabled) ...[
            const SizedBox(height: 10),
            Divider(color: colors.primary.withValues(alpha: 0.18), height: 1),
            const SizedBox(height: 10),
            Container(
              height: 42,
              padding: const EdgeInsets.fromLTRB(12, 0, 6, 0),
              decoration: BoxDecoration(
                color: colors.background.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.36),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${state.effectiveRedeemedPoints}',
                        style: textTheme.labelLarge?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'pts',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          formatSignedCurrency(-state.bonusDiscount),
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => onAdjustPoints(-50),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '−',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => onAdjustPoints(50),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '+',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onMaxTap,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Max',
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StickyCheckoutFooter extends StatelessWidget {
  const _StickyCheckoutFooter({
    required this.state,
    required this.onPlaceOrder,
  });

  final MenuState state;
  final VoidCallback onPlaceOrder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.background.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  formatCurrency(state.subtotal),
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
            if (state.useBonuses && state.effectiveRedeemedPoints > 0) ...[
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Bonus Points (−${state.effectiveRedeemedPoints} pts)',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    formatSignedCurrency(-state.bonusDiscount),
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  formatCurrency(state.finalTotal),
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: state.isPlacingOrder ? null : onPlaceOrder,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 46,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: state.isPlacingOrder
                      ? colors.primaryDisabled
                      : colors.primary,
                  borderRadius: radii.buttonBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Place Order · Pickup ${state.pickupTime.summaryLabel}',
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimary,
                      ),
                    ),
                    Text(
                      '${formatCurrency(state.finalTotal)} →',
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
