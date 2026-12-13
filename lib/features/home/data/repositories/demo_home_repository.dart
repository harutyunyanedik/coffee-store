import '../../../../core/network/result.dart';
import '../../../../flavors/partner_config.dart';
import '../../../../flavors/partner_flavor.dart';
import '../../domain/entities/active_order_summary.dart';
import '../../domain/entities/branch_entity.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/entities/loyalty_summary.dart';
import '../../domain/repositories/home_repository.dart';

/// Partner-aware demo implementation of [HomeRepository].
///
/// Replace with an API-backed repository in `service_locator.dart` once
/// backend endpoints are ready.
class DemoHomeRepository implements HomeRepository {
  DemoHomeRepository(this._config);

  final PartnerConfig _config;

  @override
  Future<Result<HomeOverview>> fetchHomeOverview() async {
    return switch (_config.flavor) {
      PartnerFlavor.coffee86 => const Success<HomeOverview>(
          HomeOverview(
            loyalty: LoyaltySummary(
              points: 1450,
              cashbackPercent: 5,
              qrVisits: 12,
              conversionRateLabel: '100 pts = \$1.00',
              memberId: '86-4920',
              qrPayload: 'coffee_86:86-4920',
            ),
            branches: [
              BranchEntity(
                id: 'c86-kentron',
                name: 'Coffee 86 · Kentron',
                address: 'Saryan St 14',
                distanceLabel: '0.3 km',
                hoursLabel: 'Open · until 22:00',
                fullScheduleLabel: 'Daily · 08:00 – 22:00 · Ready in ~5 min',
                availability: BranchAvailability.open,
                photoAssetPath: 'assets/images/branch_kentron.png',
                isHighlighted: true,
              ),
              BranchEntity(
                id: 'c86-cascade',
                name: 'Coffee 86 · Cascade',
                address: 'Tamanyan St 3',
                distanceLabel: '0.9 km',
                hoursLabel: 'Open · until 23:00',
                fullScheduleLabel: 'Daily · 09:00 – 23:00 · Ready in ~6 min',
                availability: BranchAvailability.open,
                photoAssetPath: 'assets/images/branch_cascade.png',
              ),
              BranchEntity(
                id: 'c86-northern-ave',
                name: 'Coffee 86 · Northern Ave',
                address: 'Northern Ave 8',
                distanceLabel: '1.4 km',
                hoursLabel: 'Closing soon · 21:00',
                fullScheduleLabel: 'Daily · 08:30 – 21:00 · Ready in ~5 min',
                availability: BranchAvailability.closingSoon,
                photoAssetPath: 'assets/images/branch_northern_ave.png',
              ),
            ],
            totalBranchCount: 4,
            activeOrder: ActiveOrderSummary(
              id: 'ord-204',
              orderNumber: '#86-204',
              branchName: 'Kentron',
              itemCount: 2,
              status: ActiveOrderStatus.processing,
              statusDetail: 'Barista is brewing · ~3 min',
            ),
            unreadNotificationsCount: 1,
          ),
        ),
      PartnerFlavor.sportCafe => const Success<HomeOverview>(
          HomeOverview(
            loyalty: LoyaltySummary(
              points: 820,
              cashbackPercent: 5,
              qrVisits: 7,
              conversionRateLabel: '100 pts = \$1.00',
              memberId: 'SC-1084',
              qrPayload: 'sport_cafe:SC-1084',
            ),
            branches: [
              BranchEntity(
                id: 'sc-flagship',
                name: 'Sport Cafe · Flagship',
                address: 'Saryan St 14, Yerevan',
                distanceLabel: '0.3 km',
                hoursLabel: 'Open now',
                fullScheduleLabel: 'Daily · 08:00 – 22:00 · Ready in ~5 min',
                availability: BranchAvailability.open,
                photoAssetPath: 'assets/images/branch_kentron.png',
                isHighlighted: true,
              ),
            ],
            totalBranchCount: 1,
            activeOrder: null,
            unreadNotificationsCount: 1,
          ),
        ),
    };
  }
}
