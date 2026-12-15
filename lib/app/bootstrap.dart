import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/config/app_config.dart';
import '../core/di/service_locator.dart';
import 'app.dart';
import 'app_bloc_observer.dart';

/// Application bootstrapper configuring DI, session state, and root UI.
Future<void> bootstrap([AppConfig config = AppConfig.standard]) async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await configureDependencies(config: config, autoInitializeSession: false);
  runApp(CoffeeStoreApp(config: config));
}
