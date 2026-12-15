import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Application startup gate controlling launch & regional availability routes.
enum AppStartupStatus {
  initializing,
  ready,
  countryRestricted,
  appUnavailable,
}

/// Customer authentication state supporting both guest and signed-in flows.
enum AuthStatus {
  guest,
  authenticated,
}

class AppSessionState extends Equatable {
  const AppSessionState({
    required this.startupStatus,
    required this.authStatus,
    required this.locale,
    this.themeMode = ThemeMode.system,
  });

  final AppStartupStatus startupStatus;
  final AuthStatus authStatus;
  final Locale locale;
  final ThemeMode themeMode;

  bool get isAuthenticated => authStatus == AuthStatus.authenticated;

  AppSessionState copyWith({
    AppStartupStatus? startupStatus,
    AuthStatus? authStatus,
    Locale? locale,
    ThemeMode? themeMode,
  }) {
    return AppSessionState(
      startupStatus: startupStatus ?? this.startupStatus,
      authStatus: authStatus ?? this.authStatus,
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  List<Object?> get props => [startupStatus, authStatus, locale, themeMode];
}
