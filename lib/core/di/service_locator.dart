import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../flavors/partner_config.dart';
import '../network/api_client.dart';
import '../network/token_storage.dart';
import '../router/app_router.dart';
import '../session/app_session_cubit.dart';

/// Global GetIt service locator for the white-label application.
final GetIt sl = GetIt.instance;

/// Registers all core dependencies scoped to the active [PartnerConfig].
Future<void> configureDependencies(
  PartnerConfig config, {
  TokenStorage? tokenStorageOverride,
  bool autoInitializeSession = true,
}) async {
  await sl.reset();

  sl.registerSingleton<PartnerConfig>(config);

  sl.registerSingleton<TokenStorage>(
    tokenStorageOverride ?? SecureTokenStorage(namespace: config.partnerId),
  );

  sl.registerSingleton<AppSessionCubit>(
    AppSessionCubit(
      partnerConfig: config,
      tokenStorage: sl<TokenStorage>(),
    ),
    dispose: (cubit) => cubit.close(),
  );

  final dioBundle = DioFactory.create(
    config: config,
    tokenStorage: sl<TokenStorage>(),
    localeProvider: () => sl<AppSessionCubit>().state.locale.languageCode,
    onSessionExpired: () => sl<AppSessionCubit>().signOut(),
  );

  sl.registerSingleton<Dio>(dioBundle.mainDio);
  sl.registerSingleton<Dio>(dioBundle.refreshDio, instanceName: 'refreshDio');
  sl.registerSingleton<ApiClient>(ApiClient(dioBundle.mainDio));

  sl.registerSingleton<AppRouter>(
    AppRouter(sessionCubit: sl<AppSessionCubit>()),
    dispose: (appRouter) => appRouter.dispose(),
  );

  if (autoInitializeSession) {
    await sl<AppSessionCubit>().initialize();
  }
}
