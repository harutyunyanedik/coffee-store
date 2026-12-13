import '../../../../core/network/result.dart';
import '../../../../flavors/partner_config.dart';
import '../../../../flavors/partner_flavor.dart';
import '../../../home/domain/entities/branch_entity.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/drink_item.dart';
import '../../domain/entities/drink_option.dart';
import '../../domain/entities/menu_branch.dart';
import '../../domain/entities/menu_catalog.dart';
import '../../domain/repositories/menu_repository.dart';

/// Partner-aware demo implementation of [MenuRepository].
class DemoMenuRepository implements MenuRepository {
  DemoMenuRepository(this._config);

  final PartnerConfig _config;

  static const _standardSizes = [
    DrinkSizeOption(code: 'S', volumeLabel: '200ml', priceDelta: -0.40),
    DrinkSizeOption(code: 'M', volumeLabel: '240ml', priceDelta: 0.0),
    DrinkSizeOption(code: 'L', volumeLabel: '340ml', priceDelta: 0.70),
  ];

  static const _standardMilkOptions = [
    DrinkModifierOption(id: 'whole', label: 'Whole', priceDelta: 0.0),
    DrinkModifierOption(id: 'oat', label: 'Oat', priceDelta: 0.60),
    DrinkModifierOption(id: 'almond', label: 'Almond', priceDelta: 0.60),
    DrinkModifierOption(
      id: 'lactose_free',
      label: 'Lactose-Free',
      priceDelta: 0.0,
    ),
  ];

  static const _standardSugarOptions = [
    DrinkModifierOption(id: 'no_sugar', label: 'No Sugar', priceDelta: 0.0),
    DrinkModifierOption(id: '1_spoon', label: '1 Spoon', priceDelta: 0.0),
    DrinkModifierOption(id: '2_spoons', label: '2 Spoons', priceDelta: 0.0),
    DrinkModifierOption(id: 'sweetener', label: 'Sweetener', priceDelta: 0.0),
  ];

  static const _categories = [
    'All',
    'Hot Coffee',
    'Iced Coffee',
    'Fresh',
    'Matcha & Tea',
  ];

  @override
  Future<Result<MenuCatalog>> fetchMenuCatalog() async {
    return switch (_config.flavor) {
      PartnerFlavor.coffee86 => const Success<MenuCatalog>(
          MenuCatalog(
            branches: [
              MenuBranch(
                id: 'c86-kentron',
                name: 'Coffee 86 · Kentron',
                shortName: 'Kentron',
                address: 'Saryan St 14',
                distanceLabel: '0.3 km',
                waitTimeLabel: '~5 min',
                statusLine: 'Open · ~5 min',
                availability: BranchAvailability.open,
                photoAssetPath: 'assets/images/branch_kentron.png',
                isNearest: true,
              ),
              MenuBranch(
                id: 'c86-cascade',
                name: 'Coffee 86 · Cascade',
                shortName: 'Cascade',
                address: 'Tamanyan St 3',
                distanceLabel: '0.9 km',
                waitTimeLabel: '~8 min',
                statusLine: 'Open · ~8 min',
                availability: BranchAvailability.open,
                photoAssetPath: 'assets/images/branch_cascade.png',
              ),
              MenuBranch(
                id: 'c86-northern-ave',
                name: 'Coffee 86 · Northern Ave',
                shortName: 'Northern Ave',
                address: 'Northern Ave 8',
                distanceLabel: '1.4 km',
                waitTimeLabel: '~4 min',
                statusLine: 'Closing soon · ~4 min',
                availability: BranchAvailability.closingSoon,
                photoAssetPath: 'assets/images/branch_northern_ave.png',
              ),
              MenuBranch(
                id: 'c86-komitas',
                name: 'Coffee 86 · Komitas',
                shortName: 'Komitas',
                address: 'Komitas Ave 42',
                distanceLabel: '2.6 km',
                waitTimeLabel: 'Closed',
                statusLine: 'Opens 08:30',
                availability: BranchAvailability.closed,
                photoAssetPath: 'assets/images/branch_kentron.png',
              ),
            ],
            categories: _categories,
            drinks: _coffee86Drinks,
            availableBonusPoints: 1450,
            cashbackPercent: 5,
            regionLabel: 'Near Yerevan',
          ),
        ),
      PartnerFlavor.sportCafe => const Success<MenuCatalog>(
          MenuCatalog(
            branches: [
              MenuBranch(
                id: 'sc-flagship',
                name: 'Sport Cafe · Flagship',
                shortName: 'Flagship',
                address: 'Saryan St 14, Yerevan',
                distanceLabel: '0.3 km',
                waitTimeLabel: '~5 min',
                statusLine: 'Open · ~5 min',
                availability: BranchAvailability.open,
                photoAssetPath: 'assets/images/branch_kentron.png',
                isNearest: true,
              ),
            ],
            categories: _categories,
            drinks: _sportCafeDrinks,
            availableBonusPoints: 820,
            cashbackPercent: 5,
            regionLabel: 'Near Yerevan',
          ),
        ),
    };
  }

  @override
  Future<Result<PlacedOrderReceipt>> placeOrder({
    required MenuBranch branch,
    required List<CartItem> items,
    required PickupTimeOption pickupTime,
    required PaymentMethodOption paymentMethod,
    required int redeemedPoints,
    required double totalPaid,
    required int earnedPoints,
  }) async {
    final pickupSummary = switch (pickupTime) {
      PickupTimeOption.asap => 'ASAP · ${branch.waitTimeLabel}',
      PickupTimeOption.in15Min => 'In 15 min',
      PickupTimeOption.in30Min => 'In 30 min',
    };

    return Success<PlacedOrderReceipt>(
      PlacedOrderReceipt(
        orderNumber: '#${_config.badgeCode}-204',
        branchName: branch.name,
        pickupSummary: pickupSummary,
        paymentLabel: paymentMethod.title,
        totalPaid: totalPaid,
        bonusesUsed: redeemedPoints,
        bonusesEarned: earnedPoints,
      ),
    );
  }

  static const _coffee86Drinks = [
    DrinkItem(
      id: 'c86-cappuccino',
      name: 'Signature Cappuccino',
      shortDescription: 'Double espresso · velvety microfoam',
      detailDescription: 'Double house espresso · steamed silky microfoam',
      category: 'Hot Coffee',
      basePrice: 3.90,
      photoAssetPath: 'assets/images/drink_cappuccino.png',
      tag: DrinkTag.popular,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-oat-latte',
      name: 'Salted Caramel Oat Latte',
      shortDescription: 'House roast · creamy oat milk',
      detailDescription: 'House espresso · salted caramel · steamed oat milk',
      category: 'Hot Coffee',
      basePrice: 4.50,
      photoAssetPath: 'assets/images/drink_oat_latte.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'oat',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-flat-white',
      name: 'Flat White 86',
      shortDescription: 'Single origin · balanced & rich',
      detailDescription: 'Double ristretto · textured microfoam',
      category: 'Hot Coffee',
      basePrice: 3.70,
      photoAssetPath: 'assets/images/drink_flat_white.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-v60',
      name: 'Ethiopia V60 Pour Over',
      shortDescription: 'Floral bergamot · jasmine & peach',
      detailDescription: 'Washed Yirgacheffe · bright floral clarity',
      category: 'Hot Coffee',
      basePrice: 4.80,
      photoAssetPath: 'assets/images/drink_v60.png',
      tag: DrinkTag.isNew,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-iced-latte',
      name: 'Iced Caramel Oat Latte',
      shortDescription: 'Double shot · house caramel · iced oat milk',
      detailDescription: 'Chilled espresso over ice with oat milk & caramel',
      category: 'Iced Coffee',
      basePrice: 4.90,
      photoAssetPath: 'assets/images/drink_oat_latte.png',
      tag: DrinkTag.popular,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'oat',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-cold-brew-tonic',
      name: 'Cold Brew Tonic',
      shortDescription: '18-hour steep · citrus tonic',
      detailDescription: 'Slow-steeped cold brew over botanical tonic & orange',
      category: 'Iced Coffee',
      basePrice: 4.40,
      photoAssetPath: 'assets/images/drink_v60.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-orange-espresso',
      name: 'Fresh Orange Espresso',
      shortDescription: 'Cold-pressed Valencia orange · double shot',
      detailDescription: 'Freshly squeezed orange juice layered with espresso',
      category: 'Fresh',
      basePrice: 4.60,
      photoAssetPath: 'assets/images/drink_v60.png',
      tag: DrinkTag.isNew,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'c86-matcha',
      name: 'Ceremonial Matcha Latte',
      shortDescription: 'Uji first-harvest matcha · silky milk',
      detailDescription: 'Stone-ground Uji matcha whisked with steamed milk',
      category: 'Matcha & Tea',
      basePrice: 4.70,
      photoAssetPath: 'assets/images/drink_cappuccino.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'oat',
      defaultSugarId: 'no_sugar',
    ),
  ];

  static const _sportCafeDrinks = [
    DrinkItem(
      id: 'sc-protein-cappuccino',
      name: 'Protein Cappuccino',
      shortDescription: 'Double espresso · 20g whey microfoam',
      detailDescription: 'Double espresso · velvety high-protein microfoam',
      category: 'Hot Coffee',
      basePrice: 4.20,
      photoAssetPath: 'assets/images/drink_cappuccino.png',
      tag: DrinkTag.popular,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'sc-oat-latte',
      name: 'Recovery Oat Latte',
      shortDescription: 'House roast · creamy oat milk',
      detailDescription: 'Double espresso · steamed oat milk · zero refined sugar',
      category: 'Hot Coffee',
      basePrice: 4.50,
      photoAssetPath: 'assets/images/drink_oat_latte.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'oat',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'sc-flat-white',
      name: 'Clean Flat White',
      shortDescription: 'Single origin · balanced & rich',
      detailDescription: 'Double ristretto · low-fat silky microfoam',
      category: 'Hot Coffee',
      basePrice: 3.80,
      photoAssetPath: 'assets/images/drink_flat_white.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'sc-v60',
      name: 'Clean Fuel Pour Over',
      shortDescription: 'Floral bergamot · zero calories',
      detailDescription: 'Single-origin filter brew · crisp citrus finish',
      category: 'Hot Coffee',
      basePrice: 4.60,
      photoAssetPath: 'assets/images/drink_v60.png',
      tag: DrinkTag.isNew,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'sc-iced-protein-latte',
      name: 'Protein Iced Latte',
      shortDescription: 'Double espresso · 24g whey · oat milk',
      detailDescription: 'Iced espresso · 24g vanilla whey · oat milk',
      category: 'Iced Coffee',
      basePrice: 4.80,
      photoAssetPath: 'assets/images/drink_oat_latte.png',
      tag: DrinkTag.popular,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'oat',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'sc-electrolyte-citrus',
      name: 'Citrus Electrolyte Espresso',
      shortDescription: 'Cold-pressed orange · electrolytes',
      detailDescription: 'Fresh orange · espresso shot · sea mineral boost',
      category: 'Fresh',
      basePrice: 4.70,
      photoAssetPath: 'assets/images/drink_v60.png',
      tag: DrinkTag.isNew,
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'whole',
      defaultSugarId: 'no_sugar',
    ),
    DrinkItem(
      id: 'sc-matcha',
      name: 'Antioxidant Matcha Latte',
      shortDescription: 'Ceremonial Uji matcha · oat milk',
      detailDescription: 'Sustained L-theanine focus with creamy oat milk',
      category: 'Matcha & Tea',
      basePrice: 4.80,
      photoAssetPath: 'assets/images/drink_cappuccino.png',
      sizes: _standardSizes,
      milkOptions: _standardMilkOptions,
      sugarOptions: _standardSugarOptions,
      defaultSizeCode: 'M',
      defaultMilkId: 'oat',
      defaultSugarId: 'no_sugar',
    ),
  ];
}
