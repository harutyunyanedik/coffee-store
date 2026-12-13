import 'package:equatable/equatable.dart';

enum PickupTimeOption {
  asap(chipLabel: 'ASAP (~5m)', summaryLabel: 'ASAP'),
  in15Min(chipLabel: 'In 15 min', summaryLabel: 'In 15 min'),
  in30Min(chipLabel: 'In 30 min', summaryLabel: 'In 30 min');

  const PickupTimeOption({
    required this.chipLabel,
    required this.summaryLabel,
  });

  final String chipLabel;
  final String summaryLabel;
}

enum PaymentMethodOption {
  applePay(title: 'Apple Pay', subtitle: 'Express'),
  savedCard(title: 'Card ···· 4821', subtitle: 'Visa Debit'),
  atCounter(title: 'At Counter', subtitle: 'On pickup');

  const PaymentMethodOption({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;
}

class PlacedOrderReceipt extends Equatable {
  const PlacedOrderReceipt({
    required this.orderNumber,
    required this.branchName,
    required this.pickupSummary,
    required this.paymentLabel,
    required this.totalPaid,
    required this.bonusesUsed,
    required this.bonusesEarned,
  });

  final String orderNumber;
  final String branchName;
  final String pickupSummary;
  final String paymentLabel;
  final double totalPaid;
  final int bonusesUsed;
  final int bonusesEarned;

  @override
  List<Object?> get props => [
        orderNumber,
        branchName,
        pickupSummary,
        paymentLabel,
        totalPaid,
        bonusesUsed,
        bonusesEarned,
      ];
}
