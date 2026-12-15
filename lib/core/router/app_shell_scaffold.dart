import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Persistent 5-tab Liquid Glass shell scaffold matching Figma node `35:93`.
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static List<_NavItem> _localizedItems(AppLocalizations l10n) => [
        _NavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: l10n.navHome,
        ),
        _NavItem(
          icon: Icons.coffee_outlined,
          activeIcon: Icons.coffee_rounded,
          label: l10n.navMenu,
        ),
        _NavItem(
          icon: Icons.qr_code_2_rounded,
          activeIcon: Icons.qr_code_2_rounded,
          label: l10n.navQr,
        ),
        _NavItem(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long_rounded,
          label: l10n.navOrders,
        ),
        _NavItem(
          icon: Icons.more_horiz_rounded,
          activeIcon: Icons.more_horiz_rounded,
          label: l10n.navMore,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final items = _localizedItems(context.l10n);
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      backgroundColor: colors.background,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: SizedBox(
          height: 64,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: colors.background.withValues(alpha: 0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      height: 64,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: colors.onSurface.withValues(alpha: 0.24),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.55, 1.0],
                          colors: [
                            colors.onSurface.withValues(alpha: 0.10),
                            colors.onSurface.withValues(alpha: 0.02),
                            colors.onSurface.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          _buildTab(
                            item: items[0],
                            branchIndex: 0,
                            isSelected: currentIndex == 0,
                            colors: colors,
                            textTheme: textTheme,
                          ),
                          _buildTab(
                            item: items[1],
                            branchIndex: 1,
                            isSelected: currentIndex == 1,
                            colors: colors,
                            textTheme: textTheme,
                          ),
                          const SizedBox(width: 64),
                          _buildTab(
                            item: items[3],
                            branchIndex: 2,
                            isSelected: currentIndex == 2,
                            colors: colors,
                            textTheme: textTheme,
                          ),
                          _buildTab(
                            item: items[4],
                            branchIndex: 3,
                            isSelected: currentIndex == 3,
                            colors: colors,
                            textTheme: textTheme,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -11,
                child: GestureDetector(
                  onTap: () => context.push(AppRoutes.qr),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.background.withValues(alpha: 0.85),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.36),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Semantics(
                      label: items[2].label,
                      child: Icon(
                        items[2].activeIcon,
                        color: colors.onPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab({
    required _NavItem item,
    required int branchIndex,
    required bool isSelected,
    required AppColors colors,
    required TextTheme textTheme,
  }) {
    final inactiveColor = colors.onSurface.withValues(alpha: 0.58);

    return Expanded(
      child: GestureDetector(
        onTap: () => _onTap(branchIndex),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: isSelected
                ? Border.all(
                    color: colors.primary.withValues(alpha: 0.48),
                  )
                : null,
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.primary.withValues(alpha: 0.22),
                      colors.primary.withValues(alpha: 0.08),
                    ],
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? item.activeIcon : item.icon,
                size: 20,
                color: isSelected ? colors.primary : inactiveColor,
              ),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0,
                      color: isSelected ? colors.primary : inactiveColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}
