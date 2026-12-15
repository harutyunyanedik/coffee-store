import '../../../../core/network/result.dart';
import '../../../home/domain/entities/loyalty_summary.dart';
import '../../domain/repositories/qr_repository.dart';

/// Demo implementation of [QrRepository] for the Coffee Store app.
class DemoQrRepository implements QrRepository {
  @override
  Future<Result<LoyaltySummary>> fetchLoyaltySummary() async {
    return const Success<LoyaltySummary>(
      LoyaltySummary(
        points: 1450,
        cashbackPercent: 5,
        qrVisits: 12,
        conversionRateLabel: '100 pts = \$1.00',
        memberId: 'CS-4920',
        qrPayload: 'coffee_store:CS-4920',
      ),
    );
  }
}
