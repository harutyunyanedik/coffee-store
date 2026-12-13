import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/splash/domain/entities/startup_check_result.dart';
import '../../flavors/partner_config.dart';
import '../network/token_storage.dart';
import 'app_session_state.dart';

/// Global session cubit managing startup gating, auth state, and active locale.
class AppSessionCubit extends Cubit<AppSessionState> {
  AppSessionCubit({
    required PartnerConfig partnerConfig,
    required TokenStorage tokenStorage,
  })  : _tokenStorage = tokenStorage,
        super(
          AppSessionState(
            startupStatus: AppStartupStatus.initializing,
            authStatus: AuthStatus.guest,
            locale: partnerConfig.defaultLocale,
          ),
        );

  final TokenStorage _tokenStorage;

  /// Bootstraps session state by checking stored credentials.
  Future<void> initialize() async {
    final accessToken = await _tokenStorage.getAccessToken();
    final hasToken = accessToken != null && accessToken.isNotEmpty;
    if (isClosed) return;
    emit(
      state.copyWith(
        startupStatus: AppStartupStatus.ready,
        authStatus: hasToken ? AuthStatus.authenticated : AuthStatus.guest,
      ),
    );
  }

  /// Applies the completed startup check from [SplashCubit].
  void applyStartupResult(StartupCheckResult result) {
    switch (result) {
      case StartupReady(:final isAuthenticated):
        emit(
          state.copyWith(
            startupStatus: AppStartupStatus.ready,
            authStatus:
                isAuthenticated ? AuthStatus.authenticated : AuthStatus.guest,
          ),
        );
      case StartupCountryRestricted():
        emit(state.copyWith(startupStatus: AppStartupStatus.countryRestricted));
      case StartupAppUnavailable():
        emit(state.copyWith(startupStatus: AppStartupStatus.appUnavailable));
    }
  }

  void setRestriction(AppStartupStatus status) {
    if (status != AppStartupStatus.countryRestricted &&
        status != AppStartupStatus.appUnavailable) {
      return;
    }
    emit(state.copyWith(startupStatus: status));
  }

  void markAuthenticated() {
    emit(state.copyWith(authStatus: AuthStatus.authenticated));
  }

  Future<void> signOut() async {
    await _tokenStorage.clear();
    if (isClosed) return;
    emit(state.copyWith(authStatus: AuthStatus.guest));
  }

  void setLocale(Locale locale) {
    if (state.locale == locale) return;
    emit(state.copyWith(locale: locale));
  }
}
