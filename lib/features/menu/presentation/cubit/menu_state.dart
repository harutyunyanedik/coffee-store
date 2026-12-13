import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/network/app_failure.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/drink_item.dart';
import '../../domain/entities/menu_branch.dart';
import '../../domain/entities/menu_catalog.dart';

enum MenuLoadStatus {
  initial,
  loading,
  loaded,
  failure,
}

class MenuState extends Equatable {
  const MenuState({
    this.status = MenuLoadStatus.initial,
    this.catalog,
    this.failure,
    this.selectedBranch,
    this.selectedCategory = 'Hot Coffee',
    this.searchQuery = '',
    this.isSearchOpen = false,
    this.cartItems = const [],
    this.pickupTime = PickupTimeOption.asap,
    this.paymentMethod = PaymentMethodOption.applePay,
    this.useBonuses = false,
    this.redeemedPoints = 200,
    this.isPlacingOrder = false,
    this.lastReceipt,
  });

  final MenuLoadStatus status;
  final MenuCatalog? catalog;
  final AppFailure? failure;
  final MenuBranch? selectedBranch;
  final String selectedCategory;
  final String searchQuery;
  final bool isSearchOpen;
  final List<CartItem> cartItems;
  final PickupTimeOption pickupTime;
  final PaymentMethodOption paymentMethod;
  final bool useBonuses;
  final int redeemedPoints;
  final bool isPlacingOrder;
  final PlacedOrderReceipt? lastReceipt;

  List<DrinkItem> get filteredDrinks {
    final drinks = catalog?.drinks ?? const [];
    final query = searchQuery.trim().toLowerCase();

    return drinks.where((drink) {
      final matchesCategory =
          selectedCategory == 'All' || drink.category == selectedCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return drink.name.toLowerCase().contains(query) ||
          drink.shortDescription.toLowerCase().contains(query);
    }).toList();
  }

  int get totalItemCount =>
      cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      cartItems.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  int get availableBonusPoints => catalog?.availableBonusPoints ?? 0;

  int get maxRedeemablePoints =>
      math.min(availableBonusPoints, (subtotal * 100).round());

  int get effectiveRedeemedPoints {
    if (!useBonuses || maxRedeemablePoints <= 0) return 0;
    return redeemedPoints.clamp(0, maxRedeemablePoints);
  }

  double get bonusDiscount => effectiveRedeemedPoints / 100.0;

  double get finalTotal => math.max(0.0, subtotal - bonusDiscount);

  int get cashbackPointsEarned =>
      (finalTotal * (catalog?.cashbackPercent ?? 5)).round();

  int quantityForDrink(String drinkId) {
    return cartItems
        .where((item) => item.drink.id == drinkId)
        .fold<int>(0, (sum, item) => sum + item.quantity);
  }

  MenuState copyWith({
    MenuLoadStatus? status,
    MenuCatalog? catalog,
    AppFailure? failure,
    MenuBranch? selectedBranch,
    String? selectedCategory,
    String? searchQuery,
    bool? isSearchOpen,
    List<CartItem>? cartItems,
    PickupTimeOption? pickupTime,
    PaymentMethodOption? paymentMethod,
    bool? useBonuses,
    int? redeemedPoints,
    bool? isPlacingOrder,
    PlacedOrderReceipt? lastReceipt,
    bool clearSelectedBranch = false,
    bool clearFailure = false,
    bool clearReceipt = false,
  }) {
    return MenuState(
      status: status ?? this.status,
      catalog: catalog ?? this.catalog,
      failure: clearFailure ? null : (failure ?? this.failure),
      selectedBranch:
          clearSelectedBranch ? null : (selectedBranch ?? this.selectedBranch),
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearchOpen: isSearchOpen ?? this.isSearchOpen,
      cartItems: cartItems ?? this.cartItems,
      pickupTime: pickupTime ?? this.pickupTime,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      useBonuses: useBonuses ?? this.useBonuses,
      redeemedPoints: redeemedPoints ?? this.redeemedPoints,
      isPlacingOrder: isPlacingOrder ?? this.isPlacingOrder,
      lastReceipt: clearReceipt ? null : (lastReceipt ?? this.lastReceipt),
    );
  }

  @override
  List<Object?> get props => [
        status,
        catalog,
        failure,
        selectedBranch,
        selectedCategory,
        searchQuery,
        isSearchOpen,
        cartItems,
        pickupTime,
        paymentMethod,
        useBonuses,
        redeemedPoints,
        isPlacingOrder,
        lastReceipt,
      ];
}
