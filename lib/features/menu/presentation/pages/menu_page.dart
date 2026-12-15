import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/home_formatters.dart';
import '../../domain/entities/menu_branch.dart';
import '../../domain/entities/menu_catalog.dart';
import '../cubit/menu_cubit.dart';
import '../cubit/menu_state.dart';
import '../widgets/branch_picker_view.dart';
import '../widgets/drink_detail_sheet.dart';
import '../widgets/drink_menu_card.dart';
import '../widgets/floating_cart_pill.dart';

/// White-label `02 · Menu` screen supporting Single-Branch (`02A`),
/// Select a Café (`02B`), Branch Menu (`02C`), and Drink Detail Sheet (`02D`).
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MenuCubit>.value(
      value: sl<MenuCubit>(),
      child: const _MenuView(),
    );
  }
}

class _MenuView extends StatefulWidget {
  const _MenuView();

  @override
  State<_MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<_MenuView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = sl<MenuCubit>();
    if (cubit.state.status == MenuLoadStatus.initial) {
      cubit.load();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
              final catalog = state.catalog;
              final branch = state.selectedBranch;
              final showCartPill =
                  branch != null && state.totalItemCount > 0;

              return Stack(
                children: [
                  SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      showCartPill ? 172 : 112,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Menu',
                              style: textTheme.displayMedium?.copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                height: 28 / 24,
                                color: colors.textPrimary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                final cubit = context.read<MenuCubit>();
                                if (state.isSearchOpen) {
                                  _searchController.clear();
                                }
                                cubit.toggleSearch();
                              },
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
                                  state.isSearchOpen
                                      ? Icons.close_rounded
                                      : Icons.search_rounded,
                                  size: 18,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (state.isSearchOpen) ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                context.read<MenuCubit>().setSearchQuery(value),
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search drinks, espresso...',
                              prefixIcon: Icon(Icons.search_rounded, size: 18),
                              isDense: true,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        _buildContent(
                          context,
                          state: state,
                          catalog: catalog,
                          branch: branch,
                          textTheme: textTheme,
                        ),
                      ],
                    ),
                  ),
                  if (showCartPill)
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 92,
                      child: FloatingCartPill(
                        itemCount: state.totalItemCount,
                        subtotal: state.subtotal,
                        pickupBranchShortName:
                            (catalog?.isSingleBranch ?? true)
                                ? null
                                : branch.shortName,
                        onTap: () => context.push(AppRoutes.checkout),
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

  Widget _buildContent(
    BuildContext context, {
    required MenuState state,
    required MenuCatalog? catalog,
    required MenuBranch? branch,
    required TextTheme textTheme,
  }) {
    if (catalog == null &&
        (state.status == MenuLoadStatus.initial ||
            state.status == MenuLoadStatus.loading)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: context.colors.primary),
        ),
      );
    }

    if (catalog == null && state.status == MenuLoadStatus.failure) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: context.radii.cardBorderRadius,
          border: Border.all(color: context.colors.border),
        ),
        child: Column(
          children: [
            Text(
              state.failure?.message ?? context.l10n.unableToLoadMenu,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => context.read<MenuCubit>().load(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  borderRadius: context.radii.buttonBorderRadius,
                ),
                child: Text(
                  context.l10n.retry,
                  style: textTheme.labelLarge?.copyWith(
                    color: context.colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (catalog == null) return const SizedBox.shrink();

    if (!catalog.isSingleBranch && branch == null) {
      return BranchPickerView(
        branches: catalog.branches,
        regionLabel: catalog.regionLabel,
        onSelectBranch: (selected) =>
            context.read<MenuCubit>().selectBranch(selected),
      );
    }

    final activeBranch = branch ?? catalog.branches.first;
    final drinks = state.filteredDrinks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!catalog.isSingleBranch) ...[
          _ActiveBranchSwitcherBar(
            branch: activeBranch,
            onTap: () => context.read<MenuCubit>().showBranchPicker(),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: catalog.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = catalog.categories[index];
              final isSelected = category == state.selectedCategory;
              return GestureDetector(
                onTap: () => context.read<MenuCubit>().selectCategory(category),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.primary
                        : context.colors.subtleFill,
                    borderRadius: context.radii.chipBorderRadius,
                    border: isSelected
                        ? null
                        : Border.all(color: context.colors.border),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    category,
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? context.colors.onPrimary
                          : context.colors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${state.selectedCategory.toUpperCase()} · ${drinks.length} ITEMS',
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.66,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              catalog.isSingleBranch
                  ? 'Ready ${activeBranch.waitTimeLabel}'
                  : 'Ready ${activeBranch.waitTimeLabel} · ${activeBranch.shortName}',
              style: textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
                color: context.colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (drinks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: context.radii.cardBorderRadius,
              border: Border.all(color: context.colors.border),
            ),
            child: Text(
              context.l10n.menuSearchEmpty,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          )
        else
          ...List.generate(drinks.length, (index) {
            final drink = drinks[index];
            return Padding(
              padding: EdgeInsets.only(bottom: index < drinks.length - 1 ? 8 : 0),
              child: DrinkMenuCard(
                drink: drink,
                quantityInCart: state.quantityForDrink(drink.id),
                onTap: () => DrinkDetailSheet.show(
                  context,
                  drink: drink,
                  onAdd: (size, milk, sugar, qty) {
                    context.read<MenuCubit>().addCustomizedDrink(
                          drink: drink,
                          size: size,
                          milk: milk,
                          sugar: sugar,
                          quantity: qty,
                        );
                  },
                ),
                onQuickAdd: () =>
                    context.read<MenuCubit>().quickAddDrink(drink),
                onDecrement: () =>
                    context.read<MenuCubit>().decrementDrink(drink.id),
              ),
            );
          }),
      ],
    );
  }
}

class _ActiveBranchSwitcherBar extends StatelessWidget {
  const _ActiveBranchSwitcherBar({
    required this.branch,
    required this.onTap,
  });

  final MenuBranch branch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: colors.subtleFill,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 13,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      branch.name,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.displaySmall?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: availabilityDotColor(branch.availability),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Switch café',
              style: textTheme.labelSmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
