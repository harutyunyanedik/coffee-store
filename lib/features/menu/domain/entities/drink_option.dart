import 'package:equatable/equatable.dart';

enum DrinkTag {
  none,
  popular,
  isNew,
}

class DrinkSizeOption extends Equatable {
  const DrinkSizeOption({
    required this.code,
    required this.volumeLabel,
    required this.priceDelta,
  });

  final String code;
  final String volumeLabel;
  final double priceDelta;

  @override
  List<Object?> get props => [code, volumeLabel, priceDelta];
}

class DrinkModifierOption extends Equatable {
  const DrinkModifierOption({
    required this.id,
    required this.label,
    required this.priceDelta,
  });

  final String id;
  final String label;
  final double priceDelta;

  @override
  List<Object?> get props => [id, label, priceDelta];
}
