import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/menu/presentation/pages/checkout_page.dart';
import '../../features/menu/presentation/pages/menu_page.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/more/presentation/pages/payment_methods_page.dart';
import '../../features/more/presentation/pages/profile_details_page.dart';
import '../../features/qr/presentation/pages/qr_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../session/app_session_cubit.dart';
import '../session/app_session_state.dart';
import 'app_routes.dart';
import 'app_shell_scaffold.dart';
import 'go_router_refresh_stream.dart';
import 'placeholder_screen.dart';

/// Declarative application router with reactive startup/auth guards and
/// a 5-branch stateful shell for the customer navigation bar.
class AppRouter {
  AppRouter({required AppSessionCubit sessionCubit})
      : _sessionCubit = sessionCubit,
        _refreshListenable = GoRouterRefreshStream(sessionCubit.stream) {
    router = GoRouter(
      navigatorKey: _rootKey,
      initialLocation: AppRoutes.splash,
      refreshListenable: _refreshListenable,
      redirect: _handleRedirect,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (context, state) => _fadeTransitionPage(
            state: state,
            child: const SplashPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.countryRestricted,
          pageBuilder: (context, state) => _fadeTransitionPage(
            state: state,
            child: const PlaceholderScreen(
              title: 'R01 · Country Not Available',
              routePath: AppRoutes.countryRestricted,
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.appUnavailable,
          pageBuilder: (context, state) => _fadeTransitionPage(
            state: state,
            child: const PlaceholderScreen(
              title: 'R02 · App Not Available',
              routePath: AppRoutes.appUnavailable,
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.authPhone,
          builder: (context, state) => const PlaceholderScreen(
            title: '06A · Join — Phone Entry',
            routePath: AppRoutes.authPhone,
          ),
        ),
        GoRoute(
          path: AppRoutes.authOtp,
          builder: (context, state) => const PlaceholderScreen(
            title: '06B · Join — Verify OTP',
            routePath: AppRoutes.authOtp,
          ),
        ),
        GoRoute(
          path: AppRoutes.authName,
          builder: (context, state) => const PlaceholderScreen(
            title: '06C · Join — Name Setup',
            routePath: AppRoutes.authName,
          ),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) => const CheckoutPage(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfileDetailsPage(),
        ),
        GoRoute(
          path: AppRoutes.paymentMethods,
          builder: (context, state) => const PaymentMethodsPage(),
        ),
        GoRoute(
          path: AppRoutes.qr,
          pageBuilder: (context, state) => _slideUpTransitionPage(
            state: state,
            child: const QrPage(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          pageBuilder: (context, state, navigationShell) => _fadeTransitionPage(
            state: state,
            child: AppShellScaffold(navigationShell: navigationShell),
          ),
          branches: [
            StatefulShellBranch(
              navigatorKey: _homeKey,
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _menuKey,
              routes: [
                GoRoute(
                  path: AppRoutes.menu,
                  builder: (context, state) => const MenuPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _ordersKey,
              routes: [
                GoRoute(
                  path: AppRoutes.orders,
                  builder: (context, state) => const PlaceholderScreen(
                    title: '04 · Orders',
                    routePath: AppRoutes.orders,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              navigatorKey: _moreKey,
              routes: [
                GoRoute(
                  path: AppRoutes.more,
                  builder: (context, state) => const MorePage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  final AppSessionCubit _sessionCubit;
  final GoRouterRefreshStream _refreshListenable;

  final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );
  final GlobalKey<NavigatorState> _homeKey = GlobalKey<NavigatorState>(
    debugLabel: 'homeBranch',
  );
  final GlobalKey<NavigatorState> _menuKey = GlobalKey<NavigatorState>(
    debugLabel: 'menuBranch',
  );
  final GlobalKey<NavigatorState> _ordersKey = GlobalKey<NavigatorState>(
    debugLabel: 'ordersBranch',
  );
  final GlobalKey<NavigatorState> _moreKey = GlobalKey<NavigatorState>(
    debugLabel: 'moreBranch',
  );

  late final GoRouter router;

  String? _handleRedirect(BuildContext context, GoRouterState routerState) {
    final session = _sessionCubit.state;
    final location = routerState.matchedLocation;

    switch (session.startupStatus) {
      case AppStartupStatus.initializing:
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      case AppStartupStatus.countryRestricted:
        return location == AppRoutes.countryRestricted
            ? null
            : AppRoutes.countryRestricted;
      case AppStartupStatus.appUnavailable:
        return location == AppRoutes.appUnavailable
            ? null
            : AppRoutes.appUnavailable;
      case AppStartupStatus.ready:
        if (location == AppRoutes.splash ||
            location.startsWith('/restricted')) {
          return AppRoutes.home;
        }
        final isProtected = AppRoutes.protectedPaths.contains(location);
        if (isProtected && session.authStatus == AuthStatus.guest) {
          return AppRoutes.authPhone;
        }
        if (location.startsWith('/auth') &&
            session.authStatus == AuthStatus.authenticated) {
          return AppRoutes.home;
        }
        return null;
    }
  }

  static CustomTransitionPage<void> _slideUpTransitionPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );
        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    );
  }

  static CustomTransitionPage<void> _fadeTransitionPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: child,
        );
      },
    );
  }

  void dispose() {
    _refreshListenable.dispose();
    router.dispose();
  }
}
