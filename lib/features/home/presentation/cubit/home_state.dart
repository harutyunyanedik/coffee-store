import 'package:equatable/equatable.dart';

import '../../../../core/network/app_failure.dart';
import '../../domain/entities/home_overview.dart';

enum HomeLoadStatus {
  initial,
  loading,
  loaded,
  failure,
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeLoadStatus.initial,
    this.overview,
    this.failure,
  });

  final HomeLoadStatus status;
  final HomeOverview? overview;
  final AppFailure? failure;

  HomeState copyWith({
    HomeLoadStatus? status,
    HomeOverview? overview,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      overview: overview ?? this.overview,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, overview, failure];
}
