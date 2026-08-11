import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warshaty/core/services/storage_service.dart';

void main() {
  group('StorageServiceImpl', () {
    late SharedPreferences prefs;
    late StorageServiceImpl storageService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      storageService = StorageServiceImpl(prefs);
    });

    test('locale returns default "ar" when not set', () {
      expect(storageService.locale, 'ar');
    });

    test('locale returns saved value', () async {
      await storageService.setLocale('en');
      expect(storageService.locale, 'en');
    });

    test('isDstEnabled returns default false', () {
      expect(storageService.isDstEnabled, false);
    });

    test('isDstEnabled returns saved value', () async {
      await storageService.setDstEnabled(true);
      expect(storageService.isDstEnabled, true);
    });

    test('themeMode returns default system', () {
      expect(storageService.themeMode, ThemeMode.system);
    });

    test('themeMode parses light properly', () async {
      await storageService.setThemeMode('light');
      expect(storageService.themeMode, ThemeMode.light);
    });

    test('themeMode parses dark properly', () async {
      await storageService.setThemeMode('dark');
      expect(storageService.themeMode, ThemeMode.dark);
    });

    test('timeZone returns default Africa/Cairo', () {
      expect(storageService.timeZone, 'Africa/Cairo');
    });

    test('timeZone returns saved value', () async {
      await storageService.setTimeZone('Asia/Dubai');
      expect(storageService.timeZone, 'Asia/Dubai');
    });

    test('hijriAdjustment returns default 0', () {
      expect(storageService.hijriAdjustment, 0);
    });

    test('hijriAdjustment returns saved value', () async {
      await storageService.setHijriAdjustment(-1);
      expect(storageService.hijriAdjustment, -1);
    });

    test('workshop info default values', () {
      expect(storageService.workshopName, 'ورشتي لصيانة الدراجات');
      expect(storageService.workshopPhone, '');
      expect(storageService.workshopAddress, '');
    });

    test('setWorkshopInfo saves multiple values correctly', () async {
      await storageService.setWorkshopInfo('My Shop', '12345', '123 Main St');
      expect(storageService.workshopName, 'My Shop');
      expect(storageService.workshopPhone, '12345');
      expect(storageService.workshopAddress, '123 Main St');
    });
  });
}
