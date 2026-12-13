import 'package:equatable/equatable.dart';

import 'active_order_summary.dart';
import 'branch_entity.dart';
import 'loyalty_summary.dart';

/// Aggregated payload powering the Home tab across all customer states.
class HomeOverview extends Equatable {
  const HomeOverview({
    required this.loyalty,
    required this.branches,
    required this.totalBranchCount,
    this.activeOrder,
    this.unreadNotificationsCount = 0,
  });

  final LoyaltySummary loyalty;
  final List<BranchEntity> branches;
  final int totalBranchCount;
  final ActiveOrderSummary? activeOrder;
  final int unreadNotificationsCount;

  bool get isSingleBranch => branches.length == 1;

  @override
  List<Object?> get props => [
        loyalty,
        branches,
        totalBranchCount,
        activeOrder,
        unreadNotificationsCount,
      ];
}
