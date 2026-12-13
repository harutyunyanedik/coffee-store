import 'package:equatable/equatable.dart';

/// Customer loyalty balance, cashback rate, and QR identity summary.
class LoyaltySummary extends Equatable {
  const LoyaltySummary({
    required this.points,
    required this.cashbackPercent,
    required this.qrVisits,
    required this.conversionRateLabel,
    required this.memberId,
    required this.qrPayload,
  });

  final int points;
  final int cashbackPercent;
  final int qrVisits;
  final String conversionRateLabel;
  final String memberId;
  final String qrPayload;

  @override
  List<Object?> get props => [
        points,
        cashbackPercent,
        qrVisits,
        conversionRateLabel,
        memberId,
        qrPayload,
      ];
}
