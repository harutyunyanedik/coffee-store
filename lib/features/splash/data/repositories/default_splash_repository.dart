import '../../../../core/network/token_storage.dart';
import '../../domain/entities/startup_check_result.dart';
import '../../domain/repositories/splash_repository.dart';

/// Default startup check reading stored credentials (hook point for config API).
class DefaultSplashRepository implements SplashRepository {
  DefaultSplashRepository(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  Future<StartupCheckResult> checkStartup() async {
    final accessToken = await _tokenStorage.getAccessToken();
    final hasToken = accessToken != null && accessToken.isNotEmpty;
    return StartupReady(isAuthenticated: hasToken);
  }
}
