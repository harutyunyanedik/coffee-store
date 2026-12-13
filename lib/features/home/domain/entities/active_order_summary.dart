import 'package:equatable/equatable.dart';

/// Live order lifecycle states shown on the Home active-order banner.
enum ActiveOrderStatus {
  received,
  processing,
  ready,
}

/// Summary of the customer's currently active order on the Home screen.
class ActiveOrderSummary extends Equatable {
  const ActiveOrderSummary({
    required this.id,
    required this.orderNumber,
    required this.branchName,
    required this.itemCount,
    required this.status,
    required this.statusDetail,
  });

  final String id;
  final String orderNumber;
  final String branchName;
  final int itemCount;
  final ActiveOrderStatus status;
  final String statusDetail;

  @override
  List<Object?> get props => [
        id,
        orderNumber,
        branchName,
        itemCount,
        status,
        statusDetail,
      ];
}
