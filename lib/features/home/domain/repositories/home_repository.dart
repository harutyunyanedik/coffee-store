import '../../../../core/network/result.dart';
import '../entities/home_overview.dart';

/// Contract for loading Home screen loyalty, branches, and active order data.
abstract interface class HomeRepository {
  Future<Result<HomeOverview>> fetchHomeOverview();
}
