import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/drink_item.dart';
import '../../domain/entities/drink_option.dart';
import 'menu_formatters.dart';

/// Menu drink card matching Figma `02A` / `02C`.
class DrinkMenuCard extends StatelessWidget {
  const DrinkMenuCard({
    required this.drink,
    required this.quantityInCart,
    required this.onTap,
    required this.onQuickAdd,
    required this.onDecrement,
    super.key,
  });

  final DrinkItem drink;
  final int quantityInCart;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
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
                drink.photoAssetPath,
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
                          drink.name,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.displaySmall?.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            height: 18 / 14.5,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      if (drink.tag != DrinkTag.none) ...[
                        const SizedBox(width: 8),
                        _DrinkTagBadge(tag: drink.tag),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    drink.shortDescription,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      height: 15 / 11.5,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatCurrency(drink.basePrice),
                        style: textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                      if (quantityInCart > 0)
                        QuantityStepperPill(
                          quantity: quantityInCart,
                          onDecrement: onDecrement,
                          onIncrement: onQuickAdd,
                        )
                      else
                        GestureDetector(
                          onTap: onQuickAdd,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: colors.onPrimary,
                            ),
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
    );
  }
}

class _DrinkTagBadge extends StatelessWidget {
  const _DrinkTagBadge({required this.tag});

  final DrinkTag tag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final isPopular = tag == DrinkTag.popular;
    final bgColor = isPopular ? colors.primarySoft : colors.accentSoft;
    final fgColor = isPopular ? colors.primary : colors.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fgColor.withValues(alpha: 0.30)),
      ),
      child: Text(
        isPopular ? 'Popular' : 'New',
        style: textTheme.labelSmall?.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: fgColor,
        ),
      ),
    );
  }
}
