import 'package:equatable/equatable.dart';

import 'drink_option.dart';

/// Menu drink entity with default and customizable size/milk/sugar options.
class DrinkItem extends Equatable {
  const DrinkItem({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.detailDescription,
    required this.category,
    required this.basePrice,
    required this.photoAssetPath,
    this.tag = DrinkTag.none,
    required this.sizes,
    required this.milkOptions,
    required this.sugarOptions,
    required this.defaultSizeCode,
    required this.defaultMilkId,
    required this.defaultSugarId,
  });

  final String id;
  final String name;
  final String shortDescription;
  final String detailDescription;
  final String category;
  final double basePrice;
  final String photoAssetPath;
  final DrinkTag tag;
  final List<DrinkSizeOption> sizes;
  final List<DrinkModifierOption> milkOptions;
  final List<DrinkModifierOption> sugarOptions;
  final String defaultSizeCode;
  final String defaultMilkId;
  final String defaultSugarId;

  DrinkSizeOption get defaultSize => sizes.firstWhere(
        (s) => s.code == defaultSizeCode,
        orElse: () => sizes.first,
      );

  DrinkModifierOption get defaultMilk => milkOptions.firstWhere(
        (m) => m.id == defaultMilkId,
        orElse: () => milkOptions.first,
      );

  DrinkModifierOption get defaultSugar => sugarOptions.firstWhere(
        (s) => s.id == defaultSugarId,
        orElse: () => sugarOptions.first,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        shortDescription,
        detailDescription,
        category,
        basePrice,
        photoAssetPath,
        tag,
        sizes,
        milkOptions,
        sugarOptions,
        defaultSizeCode,
        defaultMilkId,
        defaultSugarId,
      ];
}
