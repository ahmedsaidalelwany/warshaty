import 'package:intl/intl.dart';
import 'package:warshaty/l10n/app_localizations.dart';

class IanaTimeZone {
  const IanaTimeZone({
    required this.id,
    required this.displayName,
    required this.standardOffsetHours,
  });
  final String id;
  final String displayName;
  final int standardOffsetHours;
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

abstract class DateTimeService {
  IanaTimeZone get activeTimeZone;
  int get totalOffsetHours;
  DateTime adjust(DateTime dt);
  DateTime now();
  String formatTime(DateTime dt);
  String formatShortTime(DateTime dt);
  String formatDate(DateTime dt);
  String formatRelativeDate(DateTime dt, AppLocalizations l10n);
  String formatDateTime(DateTime dt);
  String formatHijriDate(DateTime dt);
}

class DateTimeServiceImpl implements DateTimeService {
  DateTimeServiceImpl({
    required this.timeZone,
    required this.isDstEnabled,
    required this.locale,
    required this.hijriAdjustment,
  });
  final String timeZone;
  final bool isDstEnabled;
  final String locale;
  final int hijriAdjustment;

  @override
  IanaTimeZone get activeTimeZone {
    return supportedTimeZones.firstWhere(
      (tz) => tz.id == timeZone,
      orElse: () => supportedTimeZones.first, // Africa/Cairo default
    );
  }

  @override
  int get totalOffsetHours {
    return activeTimeZone.standardOffsetHours + (isDstEnabled ? 1 : 0);
  }

  @override
  DateTime adjust(DateTime dt) {
    final utc = dt.isUtc ? dt : dt.toUtc();
    return utc.add(Duration(hours: totalOffsetHours));
  }

  @override
  DateTime now() {
    return adjust(DateTime.now());
  }

  @override
  String formatTime(DateTime dt) {
    final adjusted = adjust(dt);
    return DateFormat.jms(locale).format(adjusted);
  }

  @override
  String formatShortTime(DateTime dt) {
    final adjusted = adjust(dt);
    return DateFormat.jm(locale).format(adjusted);
  }

  @override
  String formatDate(DateTime dt) {
    final adjusted = adjust(dt);
    return DateFormat('dd/MM/yyyy', locale).format(adjusted);
  }

  @override
  String formatRelativeDate(DateTime dt, AppLocalizations l10n) {
    final nowDt = now();
    final target = adjust(dt);

    final todayDate = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final targetDate = DateTime(target.year, target.month, target.day);

    final diffDays = targetDate.difference(todayDate).inDays;

    if (diffDays == 0) {
      return l10n.today;
    } else if (diffDays == -1) {
      return l10n.yesterday;
    } else if (diffDays == 1) {
      return l10n.tomorrow;
    }

    return formatDate(dt);
  }

  @override
  String formatDateTime(DateTime dt) {
    return '${formatDate(dt)} - ${formatShortTime(dt)}';
  }

  @override
  String formatHijriDate(DateTime dt) {
    try {
      final adjusted = adjust(dt);
      // Apply hijri adjustment (offset in days)
      final adjustedDate = adjusted.add(Duration(days: hijriAdjustment));
      final hijri = _gregorianToHijri(
        adjustedDate.year,
        adjustedDate.month,
        adjustedDate.day,
      );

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
              'ذو الحجة',
            ]
          : [
              'Muharram',
              'Safar',
              "Rabi' al-awwal",
              "Rabi' al-thani",
              'Jumada al-ula',
              'Jumada al-thaniya',
              'Rajab',
              "Sha'ban",
              'Ramadan',
              'Shawwal',
              "Dhu al-Qi'dah",
              'Dhu al-Hijjah',
            ];

      final month = hijri['month'] ?? 1;
      final day = hijri['day'] ?? 1;
      final year = hijri['year'] ?? 1;

      // Ensure month is within valid range
      var safeMonth = month;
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
    var jd = _toJulianDay(gy, gm, gd);

    // Convert Julian Day to Hijri
    jd = jd + 1; // Adjustment

    final n = jd - 1948440 + 1;
    final q = (n / 10631).floor();
    final r = n % 10631;

    var a = (r / 354.36667).floor();
    if (a > 30) a = 30;

    final w = r - (354 * a) - ((a * 30.5).floor() - 30);

    var m = ((11 * w + 330) / 325).floor();
    if (m > 12) m = 12;
    if (m < 1) m = 1;

    var d = w - ((325 * m - 320) ~/ 11) + 1;
    if (d < 1) d = 1;
    if (d > 30) d = 30;

    final y = 30 * q + a + 1;

    return {'year': y, 'month': m, 'day': d};
  }

  /// Convert Gregorian date to Julian Day Number
  int _toJulianDay(int year, int month, int day) {
    final a = ((14 - month) / 12).floor();
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;

    return day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        (y / 4).floor() -
        (y / 100).floor() +
        (y / 400).floor() -
        32045;
  }
}
