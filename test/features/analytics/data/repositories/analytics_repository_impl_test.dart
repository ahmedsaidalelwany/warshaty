import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/analytics/data/datasources/analytics_local_data_source.dart';
import 'package:warshaty/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';

class FakeAnalyticsLocalDataSource implements AnalyticsLocalDataSource {
  bool shouldThrow = false;

  @override
  Future<CustomerActivityReport> getCustomerActivityReport() async {
    if (shouldThrow) throw Exception('DB Error');
    return const CustomerActivityReport(customers: []);
  }

  @override
  Future<InventoryPerformanceReport> getInventoryPerformanceReport() async {
    if (shouldThrow) throw Exception('DB Error');
    return const InventoryPerformanceReport(items: []);
  }

  @override
  Future<RevenueReport> getRevenueReport(DateRange range) async {
    if (shouldThrow) throw Exception('DB Error');
    return const RevenueReport(points: [], totalRevenue: 0);
  }
}

void main() {
  late AnalyticsRepositoryImpl repository;
  late FakeAnalyticsLocalDataSource fakeLocalDataSource;

  setUp(() {
    fakeLocalDataSource = FakeAnalyticsLocalDataSource();
    repository = AnalyticsRepositoryImpl(fakeLocalDataSource);
  });

  group('getRevenueReport', () {
    final tRange = DateRange(start: DateTime(2023), end: DateTime(2023, 1, 31));
    const tReport = RevenueReport(points: [], totalRevenue: 0);

    test(
      'should return RevenueReport when data source is successful',
      () async {
        final result = await repository.getRevenueReport(tRange);
        expect(result, const Right(tReport));
      },
    );

    test('should return DatabaseFailure when data source throws', () async {
      fakeLocalDataSource.shouldThrow = true;
      final result = await repository.getRevenueReport(tRange);
      expect(result, isA<Left<Failure, RevenueReport>>());
      expect(result.fold((l) => l, (r) => null), isA<DatabaseFailure>());
    });
  });

  group('getInventoryPerformanceReport', () {
    const tReport = InventoryPerformanceReport(items: []);

    test(
      'should return InventoryPerformanceReport when data source is successful',
      () async {
        final result = await repository.getInventoryPerformanceReport();
        expect(result, const Right(tReport));
      },
    );
  });

  group('getCustomerActivityReport', () {
    const tReport = CustomerActivityReport(customers: []);

    test(
      'should return CustomerActivityReport when data source is successful',
      () async {
        final result = await repository.getCustomerActivityReport();
        expect(result, const Right(tReport));
      },
    );
  });
}
