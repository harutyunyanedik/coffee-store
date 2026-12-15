import 'package:equatable/equatable.dart';

import '../../../../core/network/app_failure.dart';
import '../../domain/entities/more_overview.dart';
import '../../domain/entities/saved_payment_method.dart';

enum MoreLoadStatus {
  initial,
  loading,
  loaded,
  failure,
}

class MoreState extends Equatable {
  const MoreState({
    this.status = MoreLoadStatus.initial,
    this.overview,
    this.failure,
    this.isSavingProfile = false,
    this.isDeletingAccount = false,
  });

  final MoreLoadStatus status;
  final MoreOverview? overview;
  final AppFailure? failure;
  final bool isSavingProfile;
  final bool isDeletingAccount;

  SavedPaymentMethod? get selectedPaymentMethod {
    final data = overview;
    if (data == null || data.paymentMethods.isEmpty) return null;
    for (final method in data.paymentMethods) {
      if (method.id == data.selectedPaymentMethodId) {
        return method;
      }
    }
    return data.paymentMethods.first;
  }

  MoreState copyWith({
    MoreLoadStatus? status,
    MoreOverview? overview,
    AppFailure? failure,
    bool clearFailure = false,
    bool? isSavingProfile,
    bool? isDeletingAccount,
  }) {
    return MoreState(
      status: status ?? this.status,
      overview: overview ?? this.overview,
      failure: clearFailure ? null : (failure ?? this.failure),
      isSavingProfile: isSavingProfile ?? this.isSavingProfile,
      isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
    );
  }

  @override
  List<Object?> get props => [
        status,
        overview,
        failure,
        isSavingProfile,
        isDeletingAccount,
      ];
}
