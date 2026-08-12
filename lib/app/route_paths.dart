/// Centralized route path constants.
///
/// Eliminates hardcoded route strings from router.dart and navigation calls.
class RoutePaths {
  RoutePaths._();

  static const String splash = '/splash';
  static const String dashboard = '/';
  static const String customers = '/customers';
  static const String customerDetails = 'details/:id';
  static const String repairs = '/repairs';
  static const String repairCreate = 'create';
  static const String repairDetails = 'details/:id';
  static const String inventory = '/inventory';
  static const String barcodeScanner = 'scanner';
  static const String debts = '/debts';
  static const String settings = '/settings';
  static const String analytics = '/analytics';
  static const String more = '/more';
  static const String notifications = '/notifications';
}
