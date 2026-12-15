import 'package:equatable/equatable.dart';

import '../../../../core/network/app_failure.dart';
import '../../../home/domain/entities/loyalty_summary.dart';

enum QrLoadStatus {
  initial,
  loading,
  loaded,
  failure,
}

class QrState extends Equatable {
  const QrState({
    this.status = QrLoadStatus.initial,
    this.loyalty,
    this.failure,
  });

  final QrLoadStatus status;
  final LoyaltySummary? loyalty;
  final AppFailure? failure;

  QrState copyWith({
    QrLoadStatus? status,
    LoyaltySummary? loyalty,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return QrState(
      status: status ?? this.status,
      loyalty: loyalty ?? this.loyalty,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, loyalty, failure];
}
