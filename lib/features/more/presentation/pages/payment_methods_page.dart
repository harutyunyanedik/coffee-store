import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/saved_payment_method.dart';
import '../cubit/more_cubit.dart';
import '../cubit/more_state.dart';
import '../widgets/add_card_bottom_sheet.dart';
import '../widgets/more_subpage_header.dart';
import '../widgets/radio_check_circle.dart';

/// Payment Methods screen matching Figma `05D · Payment Methods`.
class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MoreCubit>.value(
      value: sl<MoreCubit>(),
      child: const _PaymentMethodsView(),
    );
  }
}

class _PaymentMethodsView extends StatefulWidget {
  const _PaymentMethodsView();

  @override
  State<_PaymentMethodsView> createState() => _PaymentMethodsViewState();
}

class _PaymentMethodsViewState extends State<_PaymentMethodsView> {
  @override
  void initState() {
    super.initState();
    final cubit = sl<MoreCubit>();
    if (cubit.state.status == MoreLoadStatus.initial) {
      cubit.load();
    }
  }

  void _popOrGoMore(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.more);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = sl<AppConfig>();
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: BlocBuilder<MoreCubit, MoreState>(
            builder: (context, state) {
              final overview = state.overview;

              if (overview == null &&
                  (state.status == MoreLoadStatus.initial ||
                      state.status == MoreLoadStatus.loading)) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: MoreSubpageHeader(
                        title: l10n.paymentMethods,
                        onBack: () => _popOrGoMore(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: CircularProgressIndicator(color: colors.primary),
                      ),
                    ),
                  ],
                );
              }

              if (overview == null) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: MoreSubpageHeader(
                        title: l10n.paymentMethods,
                        onBack: () => _popOrGoMore(context),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.failure?.message ??
                                    l10n.unableToLoadPaymentMethods,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.textPrimary,
                                ),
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
                        ),
                      ),
                    ),
                  ],
                );
              }

              final methods = overview.paymentMethods;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                    child: MoreSubpageHeader(
                      title: l10n.paymentMethods,
                      onBack: () => _popOrGoMore(context),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.savedPaymentMethodsHeader,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.66,
                              color: colors.onSurface.withValues(alpha: 0.60),
                            ),
                          ),
                          const SizedBox(height: 2),
                          ...List.generate(methods.length, (index) {
                            final method = methods[index];
                            final isSelected =
                                method.id == overview.selectedPaymentMethodId;
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _PaymentMethodRow(
                                  method: method,
                                  isSelected: isSelected,
                                  onTap: () => context
                                      .read<MoreCubit>()
                                      .selectPaymentMethod(method.id),
                                ),
                                if (index < methods.length - 1)
                                  Divider(
                                    height: 1,
                                    color: colors.onSurface.withValues(
                                      alpha: 0.10,
                                    ),
                                  ),
                              ],
                            );
                          }),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: () => AddCardBottomSheet.show(
                              context,
                              onAddCard: (digits, expiry) {
                                context.read<MoreCubit>().addCard(
                                      cardNumberDigits: digits,
                                      expiry: expiry,
                                    );
                              },
                            ),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.15),
                                borderRadius: radii.buttonBorderRadius,
                                border: Border.all(
                                  color: colors.primary.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Text(
                                l10n.addNewCardButton,
                                style: textTheme.labelLarge?.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Text(
                      l10n.paymentsEncryptedFooter(config.appName),
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: colors.onSurface.withValues(alpha: 0.60),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  final SavedPaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final l10n = context.l10n;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.primary.withValues(alpha: 0.18)
                          : colors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      method.badgeText,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        color: isSelected
                            ? colors.primary
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.paymentMethodTitle(method),
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.paymentMethodSubtitle(method),
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: colors.onSurface.withValues(alpha: 0.60),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RadioCheckCircle(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}
