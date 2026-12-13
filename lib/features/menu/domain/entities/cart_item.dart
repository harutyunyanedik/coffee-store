import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'drink_item.dart';
import 'drink_option.dart';

/// Configured drink line item inside the customer's active cart.
class CartItem extends Equatable {
  const CartItem({
    required this.key,
    required this.drink,
    required this.size,
    required this.milk,
    required this.sugar,
    required this.quantity,
  });

  factory CartItem.create({
    required DrinkItem drink,
    required DrinkSizeOption size,
    required DrinkModifierOption milk,
    required DrinkModifierOption sugar,
    int quantity = 1,
  }) {
    return CartItem(
      key: buildKey(
        drinkId: drink.id,
        sizeCode: size.code,
        milkId: milk.id,
        sugarId: sugar.id,
      ),
      drink: drink,
      size: size,
      milk: milk,
      sugar: sugar,
      quantity: quantity,
    );
  }

  static String buildKey({
    required String drinkId,
    required String sizeCode,
    required String milkId,
    required String sugarId,
  }) {
    return '$drinkId|$sizeCode|$milkId|$sugarId';
  }

  final String key;
  final DrinkItem drink;
  final DrinkSizeOption size;
  final DrinkModifierOption milk;
  final DrinkModifierOption sugar;
  final int quantity;

  double get unitPrice => math.max(
        0.0,
        drink.basePrice + size.priceDelta + milk.priceDelta + sugar.priceDelta,
      );

  double get lineTotal => unitPrice * quantity;

  String get customizationSummary {
    final milkLabel =
        milk.label.toLowerCase().contains('milk') ? milk.label : '${milk.label} Milk';
    final sugarLabel =
        sugar.label.contains('Spoon') ? '${sugar.label} Sugar' : sugar.label;
    return '${size.code} · $milkLabel · $sugarLabel';
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      key: key,
      drink: drink,
      size: size,
      milk: milk,
      sugar: sugar,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [key, drink, size, milk, sugar, quantity];
}
