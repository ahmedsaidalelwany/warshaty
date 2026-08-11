import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/analytics/data/datasources/analytics_local_data_source.dart';
import 'package:warshaty/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';

class MockAnalyticsLocalDataSource extends Mock implements AnalyticsLocalDataSource {}

void main() {
  late AnalyticsRepositoryImpl repository;
  late MockAnalyticsLocalDataSource mockLocalDataSource;

  setUp(() {
    mockLocalDataSource = MockAnalyticsLocalDataSource();
    repository = AnalyticsRepositoryImpl(mockLocalDataSource);
    
    registerFallbackValue(DateRange(start: DateTime(2023), end: DateTime(2024)));
  });

  group('getRevenueReport', () {
    final tRange = DateRange(start: DateTime(2023, 1, 1), end: DateTime(2023, 1, 31));
    const tReport = RevenueReport(points: [], totalRevenue: 0.0);

    test('should return RevenueReport when data source is successful', () async {
      when(() => mockLocalDataSource.getRevenueReport(any()))
          .thenAnswer((_) async => tReport);

      final result = await repository.getRevenueReport(tRange);

      expect(result, const Right(tReport));
      verify(() => mockLocalDataSource.getRevenueReport(tRange)).called(1);
    });

    test('should return DatabaseFailure when data source throws', () async {
      when(() => mockLocalDataSource.getRevenueReport(any()))
          .thenThrow(Exception('DB Error'));

      final result = await repository.getRevenueReport(tRange);

      expect(result, isA<Left<Failure, RevenueReport>>());
      expect(result.fold((l) => l, (r) => null), isA<DatabaseFailure>());
    });
  });

  group('getInventoryPerformanceReport', () {
    const tReport = InventoryPerformanceReport(items: []);

    test('should return InventoryPerformanceReport when data source is successful', () async {
      when(() => mockLocalDataSource.getInventoryPerformanceReport())
          .thenAnswer((_) async => tReport);

      final result = await repository.getInventoryPerformanceReport();

      expect(result, const Right(tReport));
      verify(() => mockLocalDataSource.getInventoryPerformanceReport()).called(1);
    });
  });

  group('getCustomerActivityReport', () {
    const tReport = CustomerActivityReport(customers: []);

    test('should return CustomerActivityReport when data source is successful', () async {
      when(() => mockLocalDataSource.getCustomerActivityReport())
          .thenAnswer((_) async => tReport);

      final result = await repository.getCustomerActivityReport();

      expect(result, const Right(tReport));
      verify(() => mockLocalDataSource.getCustomerActivityReport()).called(1);
    });
  });
}
