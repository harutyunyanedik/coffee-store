import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/home/data/repositories/demo_home_repository.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/menu/data/repositories/demo_menu_repository.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/menu/presentation/cubit/menu_cubit.dart';
import '../../features/splash/data/repositories/default_splash_repository.dart';
import '../../features/splash/domain/repositories/splash_repository.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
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
  SplashRepository? splashRepositoryOverride,
  HomeRepository? homeRepositoryOverride,
  MenuRepository? menuRepositoryOverride,
  Duration splashMinimumDuration = const Duration(milliseconds: 1050),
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

  sl.registerLazySingleton<SplashRepository>(
    () => splashRepositoryOverride ?? DefaultSplashRepository(sl<TokenStorage>()),
  );

  sl.registerFactory<SplashCubit>(
    () => SplashCubit(
      repository: sl<SplashRepository>(),
      sessionCubit: sl<AppSessionCubit>(),
      minimumDisplayDuration: splashMinimumDuration,
    ),
  );

  sl.registerLazySingleton<HomeRepository>(
    () => homeRepositoryOverride ?? DemoHomeRepository(config),
  );

  sl.registerFactory<HomeCubit>(
    () => HomeCubit(sl<HomeRepository>()),
  );

  sl.registerLazySingleton<MenuRepository>(
    () => menuRepositoryOverride ?? DemoMenuRepository(config),
  );

  sl.registerLazySingleton<MenuCubit>(
    () => MenuCubit(sl<MenuRepository>()),
    dispose: (cubit) => cubit.close(),
  );

  if (autoInitializeSession) {
    await sl<AppSessionCubit>().initialize();
  }
}
