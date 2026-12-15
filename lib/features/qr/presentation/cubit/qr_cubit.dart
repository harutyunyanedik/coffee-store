import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/qr_repository.dart';
import 'qr_state.dart';

/// Manages loading and refreshing `03A · My Bonus QR (Full-Screen)`.
class QrCubit extends Cubit<QrState> {
  QrCubit(this._repository) : super(const QrState());

  final QrRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: QrLoadStatus.loading,
        clearFailure: true,
      ),
    );
    await _fetchLoyalty();
  }

  Future<void> refresh() => _fetchLoyalty();

  Future<void> _fetchLoyalty() async {
    final result = await _repository.fetchLoyaltySummary();
    if (isClosed) return;

    result.when(
      success: (loyalty) {
        emit(
          state.copyWith(
            status: QrLoadStatus.loaded,
            loyalty: loyalty,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: state.loyalty == null
                ? QrLoadStatus.failure
                : QrLoadStatus.loaded,
            failure: failure,
          ),
        );
      },
    );
  }
}
