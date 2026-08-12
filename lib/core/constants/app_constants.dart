/// Centralized application constants.
///
/// Eliminates magic numbers and strings scattered across the codebase.
class AppConstants {
  AppConstants._();

  // ─── Design System ───────────────────────────────────────────
  static const double designWidth = 360;
  static const double designHeight = 800;

  // ─── Database & Query Limits ─────────────────────────────────
  static const int maxStockQuantity = 99999;
  static const double maxMonetaryValue = 999999;
  static const int searchQueryLimit = 50;

  // ─── UI Limits ───────────────────────────────────────────────
  static const int recentRepairsLimit = 5;

  // ─── Animation Durations (milliseconds) ──────────────────────
  static const int splashAnimationDuration = 1200;
  static const int splashNavigationDelay = 2000;

  // ─── Backup ──────────────────────────────────────────────────
  static const int backupFormatVersion = 1;
  static const String backupFilePrefix = 'warshaty_backup_';
  static const String databaseFileName = 'warshaty.sqlite';

  // ─── Default Values ──────────────────────────────────────────
  static const String defaultLocale = 'ar';
  static const String defaultTimeZone = 'Africa/Cairo';
  static const String defaultWorkshopName = 'ورشتي لصيانة الدراجات';
  static const String defaultRepairStatus = 'pending';
  static const String initialPaymentNote =
      'دفعة أولية عند التسليم / Initial payment';
}
