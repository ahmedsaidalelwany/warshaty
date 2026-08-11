import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/l10n/app_localizations_en.dart'; // We'll use english for testing relative dates
void main() async {
  await initializeDateFormatting();
  group('DateTimeServiceImpl', () {
    test('Initializes with default TimeZone if unknown ID provided', () {
      final service = DateTimeServiceImpl(
        timeZone: 'Unknown/Invalid',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );

      expect(service.activeTimeZone.id, 'Africa/Cairo'); // The default fallback
    });

    test('totalOffsetHours calculates correctly without DST', () {
      final service = DateTimeServiceImpl(
        timeZone: 'Asia/Dubai', // +4
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );

      expect(service.totalOffsetHours, 4);
    });

    test('totalOffsetHours calculates correctly with DST', () {
      final service = DateTimeServiceImpl(
        timeZone: 'America/New_York', // -5
        isDstEnabled: true,
        locale: 'en',
        hijriAdjustment: 0,
      );

      expect(service.totalOffsetHours, -4); // -5 + 1
    });

    test('adjust() converts to correct offset from UTC', () {
      final service = DateTimeServiceImpl(
        timeZone: 'Asia/Riyadh', // +3
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );

      final utcDt = DateTime.utc(2023, 1, 1, 12); // 12:00 PM UTC
      final adjusted = service.adjust(utcDt);

      expect(adjusted.hour, 15); // 3:00 PM
      expect(adjusted.isUtc, true); // It returns UTC object with shifted hours
    });

    test('formatRelativeDate returns Today for same day', () {
      final service = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );
      
      final l10n = AppLocalizationsEn();
      final now = service.now();
      
      final result = service.formatRelativeDate(now, l10n);
      expect(result, 'Today');
    });

    test('formatRelativeDate returns Yesterday for -1 day', () {
      final service = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );
      
      final l10n = AppLocalizationsEn();
      final now = service.now();
      final yesterday = now.subtract(const Duration(days: 1));
      
      final result = service.formatRelativeDate(yesterday, l10n);
      expect(result, 'Yesterday');
    });

    test('formatRelativeDate returns Tomorrow for +1 day', () {
      final service = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );
      
      final l10n = AppLocalizationsEn();
      final now = service.now();
      final tomorrow = now.add(const Duration(days: 1));
      
      final result = service.formatRelativeDate(tomorrow, l10n);
      expect(result, 'Tomorrow');
    });

    test('formatRelativeDate returns formatted date for other days', () {
      final service = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );
      
      final l10n = AppLocalizationsEn();
      final now = service.now();
      final past = now.subtract(const Duration(days: 5));
      
      final result = service.formatRelativeDate(past, l10n);
      // Format is dd/MM/yyyy
      expect(result, contains('/'));
      expect(result, isNot('Today'));
      expect(result, isNot('Yesterday'));
      expect(result, isNot('Tomorrow'));
    });

    test('formatHijriDate converts Gregorian to Hijri properly (Leap year edge case)', () {
      final service = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );

      // Feb 29, 2024
      final dt = DateTime.utc(2024, 2, 29);
      final result = service.formatHijriDate(dt);
      
      // We don't need exact accurate hijri library precision, just that the algorithm doesn't crash 
      // and returns a valid formatted string.
      expect(result, isNotEmpty);
      expect(result, isNot('N/A'));
      expect(result.contains('1445'), true); // 2024 is around 1445/1446 AH
    });

    test('formatHijriDate handles hijriAdjustment correctly', () {
      final service1 = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );
      
      final service2 = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 10, // \+10 days
      );

      final dt = DateTime.utc(2023, 5, 5); // Random date
      final result1 = service1.formatHijriDate(dt);
      final result2 = service2.formatHijriDate(dt);
      
      // They should be different because of the adjustment
      expect(result1, isNot(result2));
    });

    test('formatHijriDate handles extreme dates gracefully', () {
      final service = DateTimeServiceImpl(
        timeZone: 'UTC',
        isDstEnabled: false,
        locale: 'en',
        hijriAdjustment: 0,
      );

      final dt = DateTime.utc(1900);
      final result = service.formatHijriDate(dt);
      expect(result, isNotEmpty);
      expect(result, isNot('N/A'));
    });
  });
}
