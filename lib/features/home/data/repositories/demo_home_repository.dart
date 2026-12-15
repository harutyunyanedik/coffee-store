import '../../../../core/network/result.dart';
import '../../domain/entities/active_order_summary.dart';
import '../../domain/entities/branch_entity.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/entities/loyalty_summary.dart';
import '../../domain/repositories/home_repository.dart';

/// Demo implementation of [HomeRepository] for the Coffee Store app.
///
/// Replace with an API-backed repository in `service_locator.dart` once
/// backend endpoints are ready.
class DemoHomeRepository implements HomeRepository {
  @override
  Future<Result<HomeOverview>> fetchHomeOverview() async {
    return const Success<HomeOverview>(
      HomeOverview(
        loyalty: LoyaltySummary(
          points: 1450,
          cashbackPercent: 5,
          qrVisits: 12,
          conversionRateLabel: '100 pts = \$1.00',
          memberId: 'CS-4920',
          qrPayload: 'coffee_store:CS-4920',
        ),
        branches: [
          BranchEntity(
            id: 'cs-kentron',
            name: 'Coffee Store · Kentron',
            address: 'Saryan St 14',
            distanceLabel: '0.3 km',
            hoursLabel: 'Open · until 22:00',
            fullScheduleLabel: 'Daily · 08:00 – 22:00 · Ready in ~5 min',
            availability: BranchAvailability.open,
            photoAssetPath: 'assets/images/branch_kentron.png',
            isHighlighted: true,
          ),
          BranchEntity(
            id: 'cs-cascade',
            name: 'Coffee Store · Cascade',
            address: 'Tamanyan St 3',
            distanceLabel: '0.9 km',
            hoursLabel: 'Open · until 23:00',
            fullScheduleLabel: 'Daily · 09:00 – 23:00 · Ready in ~6 min',
            availability: BranchAvailability.open,
            photoAssetPath: 'assets/images/branch_cascade.png',
          ),
          BranchEntity(
            id: 'cs-northern-ave',
            name: 'Coffee Store · Northern Ave',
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
          orderNumber: '#CS-204',
          branchName: 'Kentron',
          itemCount: 2,
          status: ActiveOrderStatus.processing,
          statusDetail: 'Barista is brewing · ~3 min',
        ),
        unreadNotificationsCount: 1,
      ),
    );
  }
}
