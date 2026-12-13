import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/session/app_session_cubit.dart';
import '../../domain/entities/startup_check_result.dart';
import '../../domain/repositories/splash_repository.dart';
import 'splash_state.dart';

/// Orchestrates the minimum launch animation hold and startup availability check.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required SplashRepository repository,
    required AppSessionCubit sessionCubit,
    this.minimumDisplayDuration = const Duration(milliseconds: 1050),
  })  : _repository = repository,
        _sessionCubit = sessionCubit,
        super(const SplashState.loading());

  final SplashRepository _repository;
  final AppSessionCubit _sessionCubit;
  final Duration minimumDisplayDuration;

  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;

    final results = await Future.wait<dynamic>([
      _repository.checkStartup(),
      Future<void>.delayed(minimumDisplayDuration),
    ]);

    if (isClosed) return;
    final startupResult = results[0] as StartupCheckResult;
    emit(SplashState(phase: SplashPhase.completed, result: startupResult));
    _sessionCubit.applyStartupResult(startupResult);
  }
}
