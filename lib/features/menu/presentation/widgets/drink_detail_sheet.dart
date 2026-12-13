import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/drink_item.dart';
import '../../domain/entities/drink_option.dart';
import 'menu_formatters.dart';

typedef CustomizedDrinkCallback = void Function(
  DrinkSizeOption size,
  DrinkModifierOption milk,
  DrinkModifierOption sugar,
  int quantity,
);

/// Bottom sheet for customizing drink size, milk, sugar, and quantity (`02D`).
class DrinkDetailSheet extends StatefulWidget {
  const DrinkDetailSheet({
    required this.drink,
    required this.onAdd,
    super.key,
  });

  final DrinkItem drink;
  final CustomizedDrinkCallback onAdd;

  static Future<void> show(
    BuildContext context, {
    required DrinkItem drink,
    required CustomizedDrinkCallback onAdd,
  }) {
    final colors = context.colors;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: colors.background.withValues(alpha: 0.68),
      builder: (_) => DrinkDetailSheet(
        drink: drink,
        onAdd: onAdd,
      ),
    );
  }

  @override
  State<DrinkDetailSheet> createState() => _DrinkDetailSheetState();
}

class _DrinkDetailSheetState extends State<DrinkDetailSheet> {
  late DrinkSizeOption _selectedSize = widget.drink.defaultSize;
  late DrinkModifierOption _selectedMilk = widget.drink.defaultMilk;
  late DrinkModifierOption _selectedSugar = widget.drink.defaultSugar;
  int _quantity = 1;

  double get _unitPrice => math.max(
        0.0,
        widget.drink.basePrice +
            _selectedSize.priceDelta +
            _selectedMilk.priceDelta +
            _selectedSugar.priceDelta,
      );

  double get _totalPrice => _unitPrice * _quantity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.90;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.98),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: colors.border),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.35],
              colors: [
                colors.onSurface.withValues(alpha: 0.06),
                colors.onSurface.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            height: 220,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  widget.drink.photoAssetPath,
                                  fit: BoxFit.cover,
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: const [0.55, 1.0],
                                      colors: [
                                        colors.surface.withValues(alpha: 0.0),
                                        colors.surface.withValues(alpha: 0.55),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.drink.name,
                                style: textTheme.displaySmall?.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  height: 24 / 20,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              formatCurrency(_totalPrice),
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.drink.detailDescription,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'SIZE',
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.66,
                                color: colors.textSecondary,
                              ),
                            ),
                            Text(
                              'Required',
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: List.generate(widget.drink.sizes.length, (i) {
                            final size = widget.drink.sizes[i];
                            final selected = size.code == _selectedSize.code;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: i < widget.drink.sizes.length - 1 ? 8 : 0,
                                ),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedSize = size),
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? colors.primarySoft
                                          : colors.subtleFill,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: selected
                                            ? colors.primary
                                            : colors.border,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${size.code} · ${size.volumeLabel}',
                                          style: textTheme.labelMedium?.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? colors.primary
                                                : colors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formatSignedCurrency(size.priceDelta),
                                          style: textTheme.bodySmall?.copyWith(
                                            fontSize: 11,
                                            color: selected
                                                ? colors.primary
                                                : colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'MILK CHOICE',
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.66,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: widget.drink.milkOptions.map((milk) {
                            final selected = milk.id == _selectedMilk.id;
                            final label = milk.priceDelta > 0
                                ? '${milk.label} ${formatSignedCurrency(milk.priceDelta)}'
                                : milk.label;
                            return _ModifierPill(
                              label: label,
                              selected: selected,
                              onTap: () => setState(() => _selectedMilk = milk),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'SUGAR CHOICE',
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.66,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: widget.drink.sugarOptions.map((sugar) {
                            final selected = sugar.id == _selectedSugar.id;
                            return _ModifierPill(
                              label: sugar.label,
                              selected: selected,
                              onTap: () =>
                                  setState(() => _selectedSugar = sugar),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: [
                      QuantityStepperPill(
                        quantity: _quantity,
                        compact: false,
                        neutralStyle: true,
                        onDecrement: () {
                          if (_quantity <= 1) return;
                          setState(() => _quantity--);
                        },
                        onIncrement: () => setState(() => _quantity++),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            widget.onAdd(
                              _selectedSize,
                              _selectedMilk,
                              _selectedSugar,
                              _quantity,
                            );
                            Navigator.of(context).pop();
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: radii.buttonBorderRadius,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Add to Cart',
                                  style: textTheme.labelLarge?.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.onPrimary,
                                  ),
                                ),
                                Text(
                                  '${formatCurrency(_totalPrice)} →',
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
  }
}

class _ModifierPill extends StatelessWidget {
  const _ModifierPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radii = context.radii;
    final textTheme = context.textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.subtleFill,
          borderRadius: radii.chipBorderRadius,
          border: Border.all(
            color: selected ? colors.primary : colors.border,
          ),
        ),
        child: Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.onPrimary : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
