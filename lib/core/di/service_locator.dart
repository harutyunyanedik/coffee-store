import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/home/data/repositories/demo_home_repository.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/menu/data/repositories/demo_menu_repository.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/menu/presentation/cubit/menu_cubit.dart';
import '../../features/more/data/repositories/demo_more_repository.dart';
import '../../features/more/domain/repositories/more_repository.dart';
import '../../features/more/presentation/cubit/more_cubit.dart';
import '../../features/qr/data/repositories/demo_qr_repository.dart';
import '../../features/qr/domain/repositories/qr_repository.dart';
import '../../features/qr/presentation/cubit/qr_cubit.dart';
import '../../features/splash/data/repositories/default_splash_repository.dart';
import '../../features/splash/domain/repositories/splash_repository.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/token_storage.dart';
import '../router/app_router.dart';
import '../session/app_session_cubit.dart';
import '../session/locale_storage.dart';
import '../session/theme_mode_storage.dart';

/// Global GetIt service locator for the Coffee Store application.
final GetIt sl = GetIt.instance;

/// Registers all core dependencies scoped to [config].
Future<void> configureDependencies({
  AppConfig config = AppConfig.standard,
  TokenStorage? tokenStorageOverride,
  LocaleStorage? localeStorageOverride,
  ThemeModeStorage? themeModeStorageOverride,
  SplashRepository? splashRepositoryOverride,
  HomeRepository? homeRepositoryOverride,
  MenuRepository? menuRepositoryOverride,
  MoreRepository? moreRepositoryOverride,
  QrRepository? qrRepositoryOverride,
  Duration splashMinimumDuration = const Duration(milliseconds: 1050),
  bool autoInitializeSession = true,
}) async {
  await sl.reset();

  sl.registerSingleton<AppConfig>(config);

  sl.registerSingleton<TokenStorage>(
    tokenStorageOverride ?? SecureTokenStorage(namespace: config.appId),
  );

  sl.registerSingleton<LocaleStorage>(
    localeStorageOverride ??
        SharedPreferencesLocaleStorage(namespace: config.appId),
  );

  sl.registerSingleton<ThemeModeStorage>(
    themeModeStorageOverride ??
        SharedPreferencesThemeModeStorage(namespace: config.appId),
  );

  sl.registerSingleton<AppSessionCubit>(
    AppSessionCubit(
      appConfig: config,
      tokenStorage: sl<TokenStorage>(),
      localeStorage: sl<LocaleStorage>(),
      themeModeStorage: sl<ThemeModeStorage>(),
    ),
    dispose: (cubit) => cubit.close(),
  );
  await sl<AppSessionCubit>().restoreLocale();
  await sl<AppSessionCubit>().restoreThemeMode();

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
    () => homeRepositoryOverride ?? DemoHomeRepository(),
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

  sl.registerLazySingleton<MoreRepository>(
    () => moreRepositoryOverride ?? DemoMoreRepository(),
  );

  sl.registerLazySingleton<MoreCubit>(
    () => MoreCubit(
      sl<MoreRepository>(),
      onPaymentMethodSynced: (option) => sl<MenuCubit>().setPaymentMethod(option),
    ),
    dispose: (cubit) => cubit.close(),
  );

  sl.registerLazySingleton<QrRepository>(
    () => qrRepositoryOverride ?? DemoQrRepository(),
  );

  sl.registerFactory<QrCubit>(
    () => QrCubit(sl<QrRepository>()),
  );

  if (autoInitializeSession) {
    await sl<AppSessionCubit>().initialize();
  }
}
