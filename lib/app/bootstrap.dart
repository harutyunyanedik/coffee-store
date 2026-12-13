import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/service_locator.dart';
import '../flavors/partner_config.dart';
import 'app.dart';
import 'app_bloc_observer.dart';

/// Shared flavor bootstrapper configuring DI, session state, and root UI.
Future<void> bootstrap(PartnerConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await configureDependencies(config, autoInitializeSession: false);
  runApp(CoffeeStoreApp(config: config));
}
