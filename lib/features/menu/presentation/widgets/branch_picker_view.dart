import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/home_formatters.dart';
import '../../domain/entities/menu_branch.dart';

/// Multi-branch café selector matching `02B · Menu (Select a Café)`.
class BranchPickerView extends StatelessWidget {
  const BranchPickerView({
    required this.branches,
    required this.regionLabel,
    required this.onSelectBranch,
    super.key,
  });

  final List<MenuBranch> branches;
  final String regionLabel;
  final ValueChanged<MenuBranch> onSelectBranch;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose a café to browse its live menu & wait time',
          style: textTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'SELECT A CAFÉ · ${branches.length} BRANCHES',
              style: textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.66,
                color: colors.textSecondary,
              ),
            ),
            Text(
              regionLabel,
              style: textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
                color: colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(branches.length, (index) {
          final branch = branches[index];
          final isOpen = branch.isOpenForOrders;

          return Padding(
            padding: EdgeInsets.only(bottom: index < branches.length - 1 ? 10 : 0),
            child: Opacity(
              opacity: isOpen ? 1.0 : 0.62,
              child: GestureDetector(
                onTap: isOpen ? () => onSelectBranch(branch) : null,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: radii.cardBorderRadius,
                    border: Border.all(
                      color: branch.isNearest
                          ? colors.primary.withValues(alpha: 0.28)
                          : colors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          branch.photoAssetPath,
                          width: 74,
                          height: 74,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    branch.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.displaySmall?.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 18 / 14,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (branch.isNearest || !isOpen) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isOpen
                                          ? colors.primarySoft
                                          : AppColors.statusDanger
                                              .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: isOpen
                                            ? colors.primary
                                                .withValues(alpha: 0.30)
                                            : AppColors.statusDanger
                                                .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Text(
                                      isOpen ? 'Nearest' : 'Closed',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0,
                                        color: isOpen
                                            ? colors.primary
                                            : AppColors.statusDanger,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${branch.address} · ${branch.distanceLabel}',
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 11.5,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: availabilityDotColor(
                                            branch.availability,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          branch.statusLine,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall?.copyWith(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isOpen ? 'Open Menu →' : 'Closed',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0,
                                    color: isOpen
                                        ? colors.primary
                                        : AppColors.statusDanger,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
