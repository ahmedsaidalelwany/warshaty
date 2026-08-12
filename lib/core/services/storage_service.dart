import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class StorageService {
  String get locale;
  Future<bool> setLocale(String code);

  bool get isDstEnabled;
  Future<bool> setDstEnabled(bool val);

  String get timeZone;
  Future<bool> setTimeZone(String tz);

  ThemeMode get themeMode;
  Future<bool> setThemeMode(String mode);

  String get workshopName;
  Future<bool> setWorkshopName(String val);

  String get workshopPhone;
  Future<bool> setWorkshopPhone(String val);

  String get workshopAddress;
  Future<bool> setWorkshopAddress(String val);

  Future<void> setWorkshopInfo(String name, String phone, String address);

  int get hijriAdjustment;
  Future<bool> setHijriAdjustment(int days);

  bool get debtDueNotificationsEnabled;
  Future<bool> setDebtDueNotificationsEnabled(bool val);

  bool get lowStockNotificationsEnabled;
  Future<bool> setLowStockNotificationsEnabled(bool val);

  bool get repairStatusNotificationsEnabled;
  Future<bool> setRepairStatusNotificationsEnabled(bool val);
}

class StorageServiceImpl implements StorageService {
  StorageServiceImpl(this._prefs);
  final SharedPreferences _prefs;

  static const String keyLocale = 'app_locale';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keyDstEnabled = 'dst_enabled';
  static const String keyTimezone = 'app_timezone';
  static const String keyWorkshopName = 'workshop_name';
  static const String keyWorkshopPhone = 'workshop_phone';
  static const String keyWorkshopAddress = 'workshop_address';
  static const String keyHijriAdjustment = 'hijri_adjustment';
  static const String keyDebtDueNotificationsEnabled =
      'debt_due_notifications_enabled';
  static const String keyLowStockNotificationsEnabled =
      'low_stock_notifications_enabled';
  static const String keyRepairStatusNotificationsEnabled =
      'repair_status_notifications_enabled';

  // Locale
  @override
  String get locale => _prefs.getString(keyLocale) ?? 'ar';
  @override
  Future<bool> setLocale(String code) => _prefs.setString(keyLocale, code);

  // DST (Daylight Saving Time)
  @override
  bool get isDstEnabled => _prefs.getBool(keyDstEnabled) ?? false;
  @override
  Future<bool> setDstEnabled(bool val) => _prefs.setBool(keyDstEnabled, val);

  // Timezone (e.g. Africa/Cairo, Asia/Riyadh, etc.)
  @override
  String get timeZone => _prefs.getString(keyTimezone) ?? 'Africa/Cairo';
  @override
  Future<bool> setTimeZone(String tz) => _prefs.setString(keyTimezone, tz);

  // Theme Mode: system, light, dark
  @override
  ThemeMode get themeMode {
    final mode = _prefs.getString(keyThemeMode) ?? 'system';
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Future<bool> setThemeMode(String mode) =>
      _prefs.setString(keyThemeMode, mode);

  // Workshop Info
  @override
  String get workshopName =>
      _prefs.getString(keyWorkshopName) ?? 'ورشتي لصيانة الدراجات';
  @override
  Future<bool> setWorkshopName(String val) =>
      _prefs.setString(keyWorkshopName, val);

  @override
  String get workshopPhone => _prefs.getString(keyWorkshopPhone) ?? '';
  @override
  Future<bool> setWorkshopPhone(String val) =>
      _prefs.setString(keyWorkshopPhone, val);

  @override
  String get workshopAddress => _prefs.getString(keyWorkshopAddress) ?? '';
  @override
  Future<bool> setWorkshopAddress(String val) =>
      _prefs.setString(keyWorkshopAddress, val);

  @override
  Future<void> setWorkshopInfo(
    String name,
    String phone,
    String address,
  ) async {
    await _prefs.setString(keyWorkshopName, name);
    await _prefs.setString(keyWorkshopPhone, phone);
    await _prefs.setString(keyWorkshopAddress, address);
  }

  // Hijri Date Adjustment (offset in days)
  @override
  int get hijriAdjustment => _prefs.getInt(keyHijriAdjustment) ?? 0;
  @override
  Future<bool> setHijriAdjustment(int days) =>
      _prefs.setInt(keyHijriAdjustment, days);

  // Notification Toggles
  @override
  bool get debtDueNotificationsEnabled =>
      _prefs.getBool(keyDebtDueNotificationsEnabled) ?? true;
  @override
  Future<bool> setDebtDueNotificationsEnabled(bool val) =>
      _prefs.setBool(keyDebtDueNotificationsEnabled, val);

  @override
  bool get lowStockNotificationsEnabled =>
      _prefs.getBool(keyLowStockNotificationsEnabled) ?? true;
  @override
  Future<bool> setLowStockNotificationsEnabled(bool val) =>
      _prefs.setBool(keyLowStockNotificationsEnabled, val);

  @override
  bool get repairStatusNotificationsEnabled =>
      _prefs.getBool(keyRepairStatusNotificationsEnabled) ?? true;
  @override
  Future<bool> setRepairStatusNotificationsEnabled(bool val) =>
      _prefs.setBool(keyRepairStatusNotificationsEnabled, val);
}
