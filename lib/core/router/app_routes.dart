/// Centralized route path definitions for root and shell routes.
abstract final class AppRoutes {
  // Root-level gates & full-screen flows
  static const String splash = '/splash';
  static const String countryRestricted = '/restricted/country';
  static const String appUnavailable = '/restricted/unavailable';

  static const String authPhone = '/auth/phone';
  static const String authOtp = '/auth/otp';
  static const String authName = '/auth/name';

  static const String checkout = '/checkout';
  static const String profile = '/profile';
  static const String paymentMethods = '/payment-methods';

  // 5-tab StatefulShellRoute branches
  static const String home = '/home';
  static const String menu = '/menu';
  static const String qr = '/qr';
  static const String orders = '/orders';
  static const String more = '/more';

  /// Routes requiring an authenticated customer session.
  static const Set<String> protectedPaths = {
    checkout,
    profile,
    paymentMethods,
  };
}
