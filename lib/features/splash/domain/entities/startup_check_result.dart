import 'package:equatable/equatable.dart';

/// Startup check outcome determining the initial destination after splash.
sealed class StartupCheckResult extends Equatable {
  const StartupCheckResult();

  @override
  List<Object?> get props => [];
}

final class StartupReady extends StartupCheckResult {
  const StartupReady({required this.isAuthenticated});

  final bool isAuthenticated;

  @override
  List<Object?> get props => [isAuthenticated];
}

final class StartupCountryRestricted extends StartupCheckResult {
  const StartupCountryRestricted();
}

final class StartupAppUnavailable extends StartupCheckResult {
  const StartupAppUnavailable();
}
