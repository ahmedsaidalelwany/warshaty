import 'package:equatable/equatable.dart';

class DateRange extends Equatable {
  DateRange({required this.start, required this.end})
      : assert(start.compareTo(end) <= 0, 'start date must be before or equal to end date');

  final DateTime start;
  final DateTime end;

  /// Returns a new DateRange spanning exactly the inclusive bounds of the two dates.
  /// Start becomes 00:00:00.000 and end becomes 23:59:59.999.
  factory DateRange.inclusiveBounds(DateTime start, DateTime end) {
    if (start.isAfter(end)) {
      throw ArgumentError('start date must be before or equal to end date');
    }
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
    return DateRange(start: s, end: e);
  }

  @override
  List<Object?> get props => [start, end];
}
