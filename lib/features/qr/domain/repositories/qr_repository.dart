import '../../../../core/network/result.dart';
import '../../../home/domain/entities/loyalty_summary.dart';

/// Contract for loading the customer's live loyalty QR code & bonus summary.
abstract class QrRepository {
  Future<Result<LoyaltySummary>> fetchLoyaltySummary();
}
