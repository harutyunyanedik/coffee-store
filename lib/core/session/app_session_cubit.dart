import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/splash/domain/entities/startup_check_result.dart';
import '../config/app_config.dart';
import '../network/token_storage.dart';
import 'app_session_state.dart';
import 'locale_storage.dart';
import 'theme_mode_storage.dart';

/// Global session cubit managing startup gating, auth state, locale, and theme mode.
class AppSessionCubit extends Cubit<AppSessionState> {
  AppSessionCubit({
    required AppConfig appConfig,
    required TokenStorage tokenStorage,
    LocaleStorage? localeStorage,
    ThemeModeStorage? themeModeStorage,
  })  : _appConfig = appConfig,
        _tokenStorage = tokenStorage,
        _localeStorage = localeStorage ?? InMemoryLocaleStorage(),
        _themeModeStorage = themeModeStorage ?? InMemoryThemeModeStorage(),
        super(
          AppSessionState(
            startupStatus: AppStartupStatus.initializing,
            authStatus: AuthStatus.guest,
            locale: appConfig.defaultLocale,
          ),
        );

  final AppConfig _appConfig;
  final TokenStorage _tokenStorage;
  final LocaleStorage _localeStorage;
  final ThemeModeStorage _themeModeStorage;

  /// Restores the previously selected locale from preferences if supported.
  Future<void> restoreLocale() async {
    final savedCode = await _localeStorage.getLocaleCode();
    if (isClosed || savedCode == null || savedCode.isEmpty) return;

    for (final supported in _appConfig.supportedLocales) {
      if (supported.languageCode == savedCode) {
        if (state.locale != supported) {
          emit(state.copyWith(locale: supported));
        }
        return;
      }
    }
  }

  /// Restores the previously selected theme mode from preferences.
  Future<void> restoreThemeMode() async {
    final savedMode = await _themeModeStorage.getThemeMode();
    if (isClosed || savedMode == null) return;
    if (state.themeMode != savedMode) {
      emit(state.copyWith(themeMode: savedMode));
    }
  }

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

  Future<void> setLocale(Locale locale) async {
    if (state.locale == locale) return;
    emit(state.copyWith(locale: locale));
    await _localeStorage.saveLocaleCode(locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    emit(state.copyWith(themeMode: mode));
    await _themeModeStorage.saveThemeMode(mode);
  }
}
