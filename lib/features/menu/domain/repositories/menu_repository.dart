import '../../../../core/network/result.dart';
import '../entities/cart_item.dart';
import '../entities/checkout_options.dart';
import '../entities/menu_branch.dart';
import '../entities/menu_catalog.dart';

/// Contract for loading partner menu catalogs and submitting pickup orders.
abstract interface class MenuRepository {
  Future<Result<MenuCatalog>> fetchMenuCatalog();

  Future<Result<PlacedOrderReceipt>> placeOrder({
    required MenuBranch branch,
    required List<CartItem> items,
    required PickupTimeOption pickupTime,
    required PaymentMethodOption paymentMethod,
    required int redeemedPoints,
    required double totalPaid,
    required int earnedPoints,
  });
}
