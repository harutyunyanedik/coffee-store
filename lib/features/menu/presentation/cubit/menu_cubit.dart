import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/drink_item.dart';
import '../../domain/entities/drink_option.dart';
import '../../domain/entities/menu_branch.dart';
import '../../domain/repositories/menu_repository.dart';
import 'menu_state.dart';

/// Shared cubit coordinating branch selection, menu filtering, cart items,
/// bonus redemption, and checkout placement across `02A`–`02H`.
class MenuCubit extends Cubit<MenuState> {
  MenuCubit(this._repository) : super(const MenuState());

  final MenuRepository _repository;
  String? _pendingBranchId;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: MenuLoadStatus.loading,
        clearFailure: true,
      ),
    );

    final result = await _repository.fetchMenuCatalog();
    if (isClosed) return;

    result.when(
      success: (catalog) {
        MenuBranch? nextBranch = state.selectedBranch;
        if (catalog.isSingleBranch) {
          nextBranch = catalog.branches.first;
        } else if (_pendingBranchId != null) {
          final match = catalog.branches.where(
            (b) => b.id == _pendingBranchId && b.isOpenForOrders,
          );
          if (match.isNotEmpty) {
            nextBranch = match.first;
          }
          _pendingBranchId = null;
        }

        emit(
          state.copyWith(
            status: MenuLoadStatus.loaded,
            catalog: catalog,
            selectedBranch: nextBranch,
            clearSelectedBranch: nextBranch == null,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: MenuLoadStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  void selectBranch(MenuBranch branch) {
    if (!branch.isOpenForOrders) return;
    final switchingBranch =
        state.selectedBranch != null && state.selectedBranch!.id != branch.id;

    emit(
      state.copyWith(
        selectedBranch: branch,
        cartItems: switchingBranch ? const [] : state.cartItems,
      ),
    );
  }

  void selectBranchById(String branchId) {
    final branches = state.catalog?.branches;
    if (branches == null) {
      _pendingBranchId = branchId;
      return;
    }
    final match = branches.where((b) => b.id == branchId && b.isOpenForOrders);
    if (match.isNotEmpty) {
      selectBranch(match.first);
    }
  }

  void showBranchPicker() {
    _pendingBranchId = null;
    if (state.catalog?.isSingleBranch ?? false) return;
    emit(state.copyWith(clearSelectedBranch: true));
  }

  void selectCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  void toggleSearch() {
    final nextOpen = !state.isSearchOpen;
    emit(
      state.copyWith(
        isSearchOpen: nextOpen,
        searchQuery: nextOpen ? state.searchQuery : '',
      ),
    );
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void quickAddDrink(DrinkItem drink) {
    addCustomizedDrink(
      drink: drink,
      size: drink.defaultSize,
      milk: drink.defaultMilk,
      sugar: drink.defaultSugar,
      quantity: 1,
    );
  }

  void decrementDrink(String drinkId) {
    final index =
        state.cartItems.lastIndexWhere((item) => item.drink.id == drinkId);
    if (index == -1) return;
    updateCartItemQuantity(state.cartItems[index].key, -1);
  }

  void addCustomizedDrink({
    required DrinkItem drink,
    required DrinkSizeOption size,
    required DrinkModifierOption milk,
    required DrinkModifierOption sugar,
    required int quantity,
  }) {
    if (quantity <= 0) return;

    final key = CartItem.buildKey(
      drinkId: drink.id,
      sizeCode: size.code,
      milkId: milk.id,
      sugarId: sugar.id,
    );

    final updated = List<CartItem>.from(state.cartItems);
    final existingIndex = updated.indexWhere((item) => item.key == key);
    if (existingIndex >= 0) {
      final existing = updated[existingIndex];
      updated[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      updated.add(
        CartItem.create(
          drink: drink,
          size: size,
          milk: milk,
          sugar: sugar,
          quantity: quantity,
        ),
      );
    }

    emit(state.copyWith(cartItems: updated));
  }

  void updateCartItemQuantity(String cartItemKey, int delta) {
    final updated = List<CartItem>.from(state.cartItems);
    final index = updated.indexWhere((item) => item.key == cartItemKey);
    if (index == -1) return;

    final nextQty = updated[index].quantity + delta;
    if (nextQty <= 0) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(quantity: nextQty);
    }

    final nextSubtotal = updated.fold<double>(
      0.0,
      (sum, item) => sum + item.lineTotal,
    );
    final nextMax = math.min(
      state.availableBonusPoints,
      (nextSubtotal * 100).round(),
    );

    emit(
      state.copyWith(
        cartItems: updated,
        redeemedPoints: state.redeemedPoints.clamp(0, nextMax),
      ),
    );
  }

  void setPickupTime(PickupTimeOption option) {
    emit(state.copyWith(pickupTime: option));
  }

  void setPaymentMethod(PaymentMethodOption option) {
    emit(state.copyWith(paymentMethod: option));
  }

  void toggleBonuses(bool enabled) {
    final maxPts = state.maxRedeemablePoints;
    final defaultPts = state.redeemedPoints > 0
        ? state.redeemedPoints.clamp(0, maxPts)
        : math.min(200, maxPts);
    emit(
      state.copyWith(
        useBonuses: enabled,
        redeemedPoints: defaultPts,
      ),
    );
  }

  void setRedeemedPoints(int points) {
    emit(
      state.copyWith(
        redeemedPoints: points.clamp(0, state.maxRedeemablePoints),
      ),
    );
  }

  void applyMaxBonuses() {
    emit(
      state.copyWith(
        useBonuses: true,
        redeemedPoints: state.maxRedeemablePoints,
      ),
    );
  }

  Future<Result<PlacedOrderReceipt>> placeOrder() async {
    final branch = state.selectedBranch;
    if (branch == null || state.cartItems.isEmpty) {
      return const Failure<PlacedOrderReceipt>(
        ValidationFailure(message: 'Select a café and add drinks to order.'),
      );
    }

    emit(state.copyWith(isPlacingOrder: true, clearFailure: true));

    final result = await _repository.placeOrder(
      branch: branch,
      items: state.cartItems,
      pickupTime: state.pickupTime,
      paymentMethod: state.paymentMethod,
      redeemedPoints: state.effectiveRedeemedPoints,
      totalPaid: state.finalTotal,
      earnedPoints: state.cashbackPointsEarned,
    );

    if (isClosed) return result;

    result.when(
      success: (receipt) {
        emit(
          state.copyWith(
            isPlacingOrder: false,
            cartItems: const [],
            useBonuses: false,
            redeemedPoints: 200,
            lastReceipt: receipt,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isPlacingOrder: false,
            failure: failure,
          ),
        );
      },
    );

    return result;
  }
}
