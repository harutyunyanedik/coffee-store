import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/service_locator.dart';
import '../core/router/app_router.dart';
import '../core/session/app_session_cubit.dart';
import '../core/session/app_session_state.dart';
import '../core/theme/app_theme.dart';
import '../flavors/partner_config.dart';

/// Root white-label application widget.
///
/// Uses strictly a single [ThemeData] built from the active [PartnerConfig].
class CoffeeStoreApp extends StatelessWidget {
  const CoffeeStoreApp({
    this.config,
    super.key,
  });

  final PartnerConfig? config;

  @override
  Widget build(BuildContext context) {
    final activeConfig = config ?? sl<PartnerConfig>();
    final sessionCubit = sl<AppSessionCubit>();
    final appRouter = sl<AppRouter>();

    return BlocProvider<AppSessionCubit>.value(
      value: sessionCubit,
      child: BlocBuilder<AppSessionCubit, AppSessionState>(
        buildWhen: (prev, next) => prev.locale != next.locale,
        builder: (context, sessionState) {
          return MaterialApp.router(
            title: activeConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(activeConfig),
            locale: sessionState.locale,
            supportedLocales: activeConfig.supportedLocales,
            routerConfig: appRouter.router,
          );
        },
      ),
    );
  }
}
