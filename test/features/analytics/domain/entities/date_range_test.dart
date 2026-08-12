import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';

void main() {
  group('DateRange', () {
    test('should allow valid date ranges', () {
      final start = DateTime(2023);
      final end = DateTime(2023, 1, 2);
      final range = DateRange(start: start, end: end);
      expect(range.start, start);
      expect(range.end, end);
    });

    test('should allow start and end to be the same date', () {
      final date = DateTime(2023);
      final range = DateRange(start: date, end: date);
      expect(range.start, date);
      expect(range.end, date);
    });

    test(
      'should throw AssertionError if start is after end in standard constructor',
      () {
        final start = DateTime(2023, 1, 2);
        final end = DateTime(2023);
        expect(
          () => DateRange(start: start, end: end),
          throwsA(isA<AssertionError>()),
        );
      },
    );

    test('inclusiveBounds should correctly expand the dates to full days', () {
      final start = DateTime(2023, 1, 1, 12, 30);
      final end = DateTime(2023, 1, 5, 14, 45);

      final range = DateRange.inclusiveBounds(start, end);

      expect(range.start, DateTime(2023, 1, 1));
      expect(range.end, DateTime(2023, 1, 6));
    });

    test(
      'inclusiveBounds should throw ArgumentError if start is after end',
      () {
        final start = DateTime(2023, 1, 2);
        final end = DateTime(2023);
        expect(
          () => DateRange.inclusiveBounds(start, end),
          throwsA(isA<ArgumentError>()),
        );
      },
    );
  });
}
