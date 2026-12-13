import 'package:equatable/equatable.dart';

import '../../domain/entities/startup_check_result.dart';

enum SplashPhase {
  loading,
  completed,
}

class SplashState extends Equatable {
  const SplashState({
    required this.phase,
    this.result,
  });

  const SplashState.loading()
      : phase = SplashPhase.loading,
        result = null;

  final SplashPhase phase;
  final StartupCheckResult? result;

  @override
  List<Object?> get props => [phase, result];
}
