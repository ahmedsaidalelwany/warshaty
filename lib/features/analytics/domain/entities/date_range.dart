import 'package:equatable/equatable.dart';

class DateRange extends Equatable {
  DateRange({required this.start, required this.end})
    : assert(
        start.compareTo(end) <= 0,
        'start date must be before or equal to end date',
      );

  /// Returns a new DateRange spanning exactly the inclusive bounds of the two dates.
  /// Start becomes 00:00:00.000 of the start date and end becomes 00:00:00.000 of the day AFTER the end date (exclusive boundary).
  factory DateRange.inclusiveBounds(DateTime start, DateTime end) {
    if (start.isAfter(end)) {
      throw ArgumentError('start date must be before or equal to end date');
    }
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(
      end.year,
      end.month,
      end.day,
    ).add(const Duration(days: 1));
    return DateRange(start: s, end: e);
  }

  final DateTime start;
  final DateTime end;

  @override
  List<Object?> get props => [start, end];
}
