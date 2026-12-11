import 'dart:ui';

import 'package:equatable/equatable.dart';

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
  });

  final AppStartupStatus startupStatus;
  final AuthStatus authStatus;
  final Locale locale;

  bool get isAuthenticated => authStatus == AuthStatus.authenticated;

  AppSessionState copyWith({
    AppStartupStatus? startupStatus,
    AuthStatus? authStatus,
    Locale? locale,
  }) {
    return AppSessionState(
      startupStatus: startupStatus ?? this.startupStatus,
      authStatus: authStatus ?? this.authStatus,
      locale: locale ?? this.locale,
    );
  }

  @override
  List<Object?> get props => [startupStatus, authStatus, locale];
}
