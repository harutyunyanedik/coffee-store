import 'package:equatable/equatable.dart';

import 'saved_payment_method.dart';
import 'user_profile.dart';

/// Aggregated data for the `05 · More` tab and its sub-pages (`05C`, `05D`).
class MoreOverview extends Equatable {
  const MoreOverview({
    required this.appVersion,
    required this.profile,
    required this.paymentMethods,
    required this.selectedPaymentMethodId,
    required this.branchCount,
    required this.notificationsEnabled,
    required this.supportEmail,
    required this.supportPhone,
    required this.supportHours,
    required this.aboutDescription,
  });

  final String appVersion;
  final UserProfile profile;
  final List<SavedPaymentMethod> paymentMethods;
  final String selectedPaymentMethodId;
  final int branchCount;
  final bool notificationsEnabled;
  final String supportEmail;
  final String supportPhone;
  final String supportHours;
  final String aboutDescription;

  MoreOverview copyWith({
    String? appVersion,
    UserProfile? profile,
    List<SavedPaymentMethod>? paymentMethods,
    String? selectedPaymentMethodId,
    int? branchCount,
    bool? notificationsEnabled,
    String? supportEmail,
    String? supportPhone,
    String? supportHours,
    String? aboutDescription,
  }) {
    return MoreOverview(
      appVersion: appVersion ?? this.appVersion,
      profile: profile ?? this.profile,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      selectedPaymentMethodId:
          selectedPaymentMethodId ?? this.selectedPaymentMethodId,
      branchCount: branchCount ?? this.branchCount,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      supportEmail: supportEmail ?? this.supportEmail,
      supportPhone: supportPhone ?? this.supportPhone,
      supportHours: supportHours ?? this.supportHours,
      aboutDescription: aboutDescription ?? this.aboutDescription,
    );
  }

  @override
  List<Object?> get props => [
        appVersion,
        profile,
        paymentMethods,
        selectedPaymentMethodId,
        branchCount,
        notificationsEnabled,
        supportEmail,
        supportPhone,
        supportHours,
        aboutDescription,
      ];
}
