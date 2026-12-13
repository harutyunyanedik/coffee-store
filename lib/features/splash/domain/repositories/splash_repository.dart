import '../entities/startup_check_result.dart';

/// Contract for evaluating startup availability and initial auth session.
abstract interface class SplashRepository {
  Future<StartupCheckResult> checkStartup();
}
