import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/config/app_config.dart';
import '../core/di/service_locator.dart';
import '../core/l10n/app_localizations.dart';
import '../core/router/app_router.dart';
import '../core/session/app_session_cubit.dart';
import '../core/session/app_session_state.dart';
import '../core/theme/app_theme.dart';

/// Root Coffee Store application widget supporting Light and Dark themes.
class CoffeeStoreApp extends StatelessWidget {
  const CoffeeStoreApp({
    this.config,
    super.key,
  });

  final AppConfig? config;

  @override
  Widget build(BuildContext context) {
    final activeConfig = config ?? sl<AppConfig>();
    final sessionCubit = sl<AppSessionCubit>();
    final appRouter = sl<AppRouter>();

    return BlocProvider<AppSessionCubit>.value(
      value: sessionCubit,
      child: BlocBuilder<AppSessionCubit, AppSessionState>(
        buildWhen: (prev, next) =>
            prev.locale != next.locale || prev.themeMode != next.themeMode,
        builder: (context, sessionState) {
          return MaterialApp.router(
            title: activeConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: sessionState.themeMode,
            locale: sessionState.locale,
            supportedLocales: activeConfig.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: appRouter.router,
          );
        },
      ),
    );
  }
}
