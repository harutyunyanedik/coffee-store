import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/branch_entity.dart';

/// Café branch entry shown in `02B · Select a Café` and `02C · Branch Menu`.
class MenuBranch extends Equatable {
  const MenuBranch({
    required this.id,
    required this.name,
    required this.shortName,
    required this.address,
    required this.distanceLabel,
    required this.waitTimeLabel,
    required this.statusLine,
    required this.availability,
    required this.photoAssetPath,
    this.isNearest = false,
  });

  final String id;
  final String name;
  final String shortName;
  final String address;
  final String distanceLabel;
  final String waitTimeLabel;
  final String statusLine;
  final BranchAvailability availability;
  final String photoAssetPath;
  final bool isNearest;

  bool get isOpenForOrders => availability != BranchAvailability.closed;

  @override
  List<Object?> get props => [
        id,
        name,
        shortName,
        address,
        distanceLabel,
        waitTimeLabel,
        statusLine,
        availability,
        photoAssetPath,
        isNearest,
      ];
}
