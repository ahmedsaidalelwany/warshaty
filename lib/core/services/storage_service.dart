import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

final storageServiceProvider = Provider<StorageService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StorageService(prefs);
});

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static const String keyLocale = 'app_locale';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keyDstEnabled = 'dst_enabled';
  static const String keyTimezone = 'app_timezone';
  static const String keyWorkshopName = 'workshop_name';
  static const String keyWorkshopPhone = 'workshop_phone';
  static const String keyWorkshopAddress = 'workshop_address';
  static const String keyHijriAdjustment = 'hijri_adjustment';

  // Locale
  String get locale => _prefs.getString(keyLocale) ?? 'ar';
  Future<bool> setLocale(String code) => _prefs.setString(keyLocale, code);

  // DST (Daylight Saving Time)
  bool get isDstEnabled => _prefs.getBool(keyDstEnabled) ?? false;
  Future<bool> setDstEnabled(bool val) => _prefs.setBool(keyDstEnabled, val);

  // Timezone (e.g. Africa/Cairo, Asia/Riyadh, etc.)
  String get timeZone => _prefs.getString(keyTimezone) ?? 'Africa/Cairo';
  Future<bool> setTimeZone(String tz) => _prefs.setString(keyTimezone, tz);

  // Theme Mode: system, light, dark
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

  Future<bool> setThemeMode(String mode) => _prefs.setString(keyThemeMode, mode);

  // Workshop Info
  String get workshopName => _prefs.getString(keyWorkshopName) ?? 'ورشتي لصيانة الدراجات';
  Future<bool> setWorkshopName(String val) => _prefs.setString(keyWorkshopName, val);

  String get workshopPhone => _prefs.getString(keyWorkshopPhone) ?? '';
  Future<bool> setWorkshopPhone(String val) => _prefs.setString(keyWorkshopPhone, val);

  String get workshopAddress => _prefs.getString(keyWorkshopAddress) ?? '';
  Future<bool> setWorkshopAddress(String val) => _prefs.setString(keyWorkshopAddress, val);

  Future<void> setWorkshopInfo(String name, String phone, String address) async {
    await _prefs.setString(keyWorkshopName, name);
    await _prefs.setString(keyWorkshopPhone, phone);
    await _prefs.setString(keyWorkshopAddress, address);
  }

  // Hijri Date Adjustment (offset in days)
  int get hijriAdjustment => _prefs.getInt(keyHijriAdjustment) ?? 0;
  Future<bool> setHijriAdjustment(int days) => _prefs.setInt(keyHijriAdjustment, days);
}
