import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import 'storage_service.dart';

class IanaTimeZone {
  final String id;
  final String displayName;
  final int standardOffsetHours;

  const IanaTimeZone({
    required this.id,
    required this.displayName,
    required this.standardOffsetHours,
  });
}

const List<IanaTimeZone> supportedTimeZones = [
  IanaTimeZone(
    id: 'Africa/Cairo',
    displayName: 'Africa/Cairo (Egypt - GMT+02:00)',
    standardOffsetHours: 2,
  ),
  IanaTimeZone(
    id: 'Asia/Riyadh',
    displayName: 'Asia/Riyadh (Saudi Arabia - GMT+03:00)',
    standardOffsetHours: 3,
  ),
  IanaTimeZone(
    id: 'Asia/Dubai',
    displayName: 'Asia/Dubai (UAE - GMT+04:00)',
    standardOffsetHours: 4,
  ),
  IanaTimeZone(
    id: 'Europe/London',
    displayName: 'Europe/London (UK - GMT+00:00)',
    standardOffsetHours: 0,
  ),
  IanaTimeZone(
    id: 'America/New_York',
    displayName: 'America/New_York (EST - GMT-05:00)',
    standardOffsetHours: -5,
  ),
  IanaTimeZone(
    id: 'UTC',
    displayName: 'UTC (Coordinated Universal Time)',
    standardOffsetHours: 0,
  ),
];

final timeZoneProvider = StateProvider<String>((ref) {
  return ref.watch(storageServiceProvider).timeZone;
});

final dstEnabledProvider = StateProvider<bool>((ref) {
  return ref.watch(storageServiceProvider).isDstEnabled;
});

final hijriAdjustmentProvider = StateProvider<int>((ref) {
  return ref.watch(storageServiceProvider).hijriAdjustment;
});

final dateTimeServiceProvider = Provider<DateTimeService>((ref) {
  final tz = ref.watch(timeZoneProvider);
  final dst = ref.watch(dstEnabledProvider);
  final locale = ref.watch(storageServiceProvider).locale;
  final hijriAdj = ref.watch(hijriAdjustmentProvider);
  return DateTimeService(timeZone: tz, isDstEnabled: dst, locale: locale, hijriAdjustment: hijriAdj);
});

class DateTimeService {
  final String timeZone;
  final bool isDstEnabled;
  final String locale;
  final int hijriAdjustment;

  DateTimeService({
    required this.timeZone,
    required this.isDstEnabled,
    required this.locale,
    required this.hijriAdjustment,
  });

  /// Retrieve active IanaTimeZone configuration
  IanaTimeZone get activeTimeZone {
    return supportedTimeZones.firstWhere(
          (tz) => tz.id == timeZone,
      orElse: () => supportedTimeZones.first, // Africa/Cairo default
    );
  }

  /// Calculates total offset hours based on active IANA TimeZone + DST offset
  int get totalOffsetHours {
    return activeTimeZone.standardOffsetHours + (isDstEnabled ? 1 : 0);
  }

  /// Adjusts a given DateTime according to selected IANA Timezone & DST setting
  DateTime adjust(DateTime dt) {
    final utc = dt.isUtc ? dt : dt.toUtc();
    return utc.add(Duration(hours: totalOffsetHours));
  }

  /// Get current time adjusted with Timezone & DST
  DateTime now() {
    return adjust(DateTime.now());
  }

  /// Format time (e.g. 10:30:45 AM / 02:00 PM / 03:00 PM)
  String formatTime(DateTime dt) {
    final adjusted = adjust(dt);
    return DateFormat.jms(locale).format(adjusted);
  }

  /// Format short time (e.g. 02:00 PM / 03:00 PM)
  String formatShortTime(DateTime dt) {
    final adjusted = adjust(dt);
    return DateFormat.jm(locale).format(adjusted);
  }

  /// Format date (e.g. 01/08/2026)
  String formatDate(DateTime dt) {
    final adjusted = adjust(dt);
    return DateFormat('dd/MM/yyyy', 'en').format(adjusted);
  }

  /// Returns localized relative date (Today, Yesterday, Tomorrow) or formatted date
  String formatRelativeDate(DateTime dt, AppLocalizations l10n) {
    final nowDt = now();
    final target = adjust(dt);

    final todayDate = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final targetDate = DateTime(target.year, target.month, target.day);

    final diffDays = targetDate
        .difference(todayDate)
        .inDays;

    if (diffDays == 0) {
      return l10n.today;
    } else if (diffDays == -1) {
      return l10n.yesterday;
    } else if (diffDays == 1) {
      return l10n.tomorrow;
    }

    return formatDate(dt);
  }

  /// Format full DateTime string
  String formatDateTime(DateTime dt) {
    return '${formatDate(dt)} - ${formatShortTime(dt)}';
  }

  /// Convert Gregorian date to Hijri date
  /// Returns formatted string like "١ محرم ١٤٤٦" or "1 Muharram 1446"
  String formatHijriDate(DateTime dt) {
    try {
      final adjusted = adjust(dt);
      // Apply hijri adjustment (offset in days)
      final adjustedDate = adjusted.add(Duration(days: hijriAdjustment));
      final hijri = _gregorianToHijri(
          adjustedDate.year, adjustedDate.month, adjustedDate.day);

      final hijriMonths = locale == 'ar'
          ? [
        'محرم',
        'صفر',
        'ربيع الأول',
        'ربيع الثاني',
        'جمادى الأولى',
        'جمادى الثانية',
        'رجب',
        'شعبان',
        'رمضان',
        'شوال',
        'ذو القعدة',
        'ذو الحجة'
      ]
          : [
        'Muharram',
        'Safar',
        'Rabi\' al-awwal',
        'Rabi\' al-thani',
        'Jumada al-ula',
        'Jumada al-thaniya',
        'Rajab',
        'Sha\'ban',
        'Ramadan',
        'Shawwal',
        'Dhu al-Qi\'dah',
        'Dhu al-Hijjah'
      ];

      final month = hijri['month'] ?? 1;
      final day = hijri['day'] ?? 1;
      final year = hijri['year'] ?? 1;
      
      // Ensure month is within valid range
      int safeMonth = month;
      if (safeMonth < 1) safeMonth = 1;
      if (safeMonth > 12) safeMonth = 12;
      
      final monthName = hijriMonths[safeMonth - 1];
      
      return '$day $monthName $year';
    } catch (e) {
      return 'N/A';
    }
  }

  /// Algorithm to convert Gregorian to Hijri calendar
  /// Using accurate Julian Day Number conversion
  Map<String, int> _gregorianToHijri(int gy, int gm, int gd) {
    // Convert Gregorian to Julian Day Number
    int jd = _toJulianDay(gy, gm, gd);
    
    // Convert Julian Day to Hijri
    jd = jd + 1; // Adjustment
    
    int n = jd - 1948440 + 1;
    int q = (n / 10631).floor();
    int r = n % 10631;
    
    int a = ((r / 354.36667).floor());
    if (a > 30) a = 30;
    
    int w = r - (354 * a) - (((a * 30.5).floor() - 30));
    
    int m = (((w + 30.5) / 29.5).floor()) + 1;
    if (m > 12) m = 12;
    if (m < 1) m = 1;
    
    int d = w - (((m - 1) * 29.5).floor());
    if (d < 1) d = 1;
    if (d > 30) d = 30;
    
    int y = 30 * q + a + 1;
    
    return {
      'year': y,
      'month': m,
      'day': d,
    };
  }

  /// Convert Gregorian date to Julian Day Number
  int _toJulianDay(int year, int month, int day) {
    int a = ((14 - month) / 12).floor();
    int y = year + 4800 - a;
    int m = month + 12 * a - 3;
    
    return day + (153 * m + 2) ~/ 5 + 365 * y + (y / 4).floor() - 
           (y / 100).floor() + (y / 400).floor() - 32045;
  }
}
