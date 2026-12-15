import 'package:equatable/equatable.dart';

enum SavedPaymentType {
  applePay,
  visa,
  mastercard,
  cash,
}

/// Customer payment method stored for checkout and shown in `05D`.
class SavedPaymentMethod extends Equatable {
  const SavedPaymentMethod({
    required this.id,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.type,
    this.expiry,
  });

  final String id;
  final String badgeText;
  final String title;
  final String subtitle;
  final SavedPaymentType type;
  final String? expiry;

  SavedPaymentMethod copyWith({
    String? id,
    String? badgeText,
    String? title,
    String? subtitle,
    SavedPaymentType? type,
    String? expiry,
  }) {
    return SavedPaymentMethod(
      id: id ?? this.id,
      badgeText: badgeText ?? this.badgeText,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      type: type ?? this.type,
      expiry: expiry ?? this.expiry,
    );
  }

  @override
  List<Object?> get props => [
        id,
        badgeText,
        title,
        subtitle,
        type,
        expiry,
      ];
}
