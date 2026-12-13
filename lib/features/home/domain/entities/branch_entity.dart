import 'package:equatable/equatable.dart';

/// Live branch availability state shown as a status dot on branch cards.
enum BranchAvailability {
  open,
  closingSoon,
  closed,
}

/// Domain entity representing a partner café branch.
class BranchEntity extends Equatable {
  const BranchEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceLabel,
    required this.hoursLabel,
    required this.fullScheduleLabel,
    required this.availability,
    required this.photoAssetPath,
    this.isHighlighted = false,
  });

  final String id;
  final String name;
  final String address;
  final String distanceLabel;
  final String hoursLabel;
  final String fullScheduleLabel;
  final BranchAvailability availability;
  final String photoAssetPath;
  final bool isHighlighted;

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        distanceLabel,
        hoursLabel,
        fullScheduleLabel,
        availability,
        photoAssetPath,
        isHighlighted,
      ];
}
