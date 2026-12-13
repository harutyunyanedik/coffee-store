import 'package:equatable/equatable.dart';

import 'drink_item.dart';
import 'menu_branch.dart';

/// Partner menu catalog containing branches, categories, drinks, and loyalty rules.
class MenuCatalog extends Equatable {
  const MenuCatalog({
    required this.branches,
    required this.categories,
    required this.drinks,
    required this.availableBonusPoints,
    required this.cashbackPercent,
    required this.regionLabel,
  });

  final List<MenuBranch> branches;
  final List<String> categories;
  final List<DrinkItem> drinks;
  final int availableBonusPoints;
  final int cashbackPercent;
  final String regionLabel;

  bool get isSingleBranch => branches.length == 1;

  @override
  List<Object?> get props => [
        branches,
        categories,
        drinks,
        availableBonusPoints,
        cashbackPercent,
        regionLabel,
      ];
}
