import '../../../../core/network/result.dart';
import '../entities/more_overview.dart';
import '../entities/user_profile.dart';

/// Contract for fetching and updating customer account & preference settings.
abstract class MoreRepository {
  Future<Result<MoreOverview>> fetchMoreOverview();

  Future<Result<UserProfile>> updateProfile(UserProfile profile);

  Future<Result<void>> deleteAccount();
}
