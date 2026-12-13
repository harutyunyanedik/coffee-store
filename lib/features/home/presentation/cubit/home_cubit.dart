import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/home_repository.dart';
import 'home_state.dart';

/// Manages Home screen loading, pull-to-refresh, and retry flows.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final HomeRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: HomeLoadStatus.loading,
        clearFailure: true,
      ),
    );

    final result = await _repository.fetchHomeOverview();
    if (isClosed) return;

    result.when(
      success: (overview) {
        emit(
          state.copyWith(
            status: HomeLoadStatus.loaded,
            overview: overview,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: HomeLoadStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> refresh() async {
    final result = await _repository.fetchHomeOverview();
    if (isClosed) return;

    result.when(
      success: (overview) {
        emit(
          state.copyWith(
            status: HomeLoadStatus.loaded,
            overview: overview,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        if (state.overview != null) return;
        emit(
          state.copyWith(
            status: HomeLoadStatus.failure,
            failure: failure,
          ),
        );
      },
    );
  }
}
