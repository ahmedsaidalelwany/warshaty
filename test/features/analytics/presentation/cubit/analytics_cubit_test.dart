import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';
import 'package:warshaty/features/analytics/domain/usecases/analytics_usecases.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_state.dart';

class MockGetRevenueReport extends Mock implements GetRevenueReport {}
class MockGetInventoryPerformanceReport extends Mock implements GetInventoryPerformanceReport {}
class MockGetCustomerActivityReport extends Mock implements GetCustomerActivityReport {}

void main() {
  late AnalyticsCubit cubit;
  late MockGetRevenueReport mockGetRevenueReport;
  late MockGetInventoryPerformanceReport mockGetInventoryPerformanceReport;
  late MockGetCustomerActivityReport mockGetCustomerActivityReport;

  setUp(() {
    mockGetRevenueReport = MockGetRevenueReport();
    mockGetInventoryPerformanceReport = MockGetInventoryPerformanceReport();
    mockGetCustomerActivityReport = MockGetCustomerActivityReport();
    
    cubit = AnalyticsCubit(
      mockGetRevenueReport,
      mockGetInventoryPerformanceReport,
      mockGetCustomerActivityReport,
    );

    registerFallbackValue(DateRange(start: DateTime(2023), end: DateTime(2024)));
    registerFallbackValue(NoParams());
  });

  tearDown(() {
    cubit.close();
  });

  group('loadAnalytics', () {
    const tRevenue = RevenueReport(points: [], totalRevenue: 0.0);
    const tInventory = InventoryPerformanceReport(items: []);
    const tCustomer = CustomerActivityReport(customers: []);

    blocTest<AnalyticsCubit, AnalyticsState>(
      'should emit [AnalyticsLoading, AnalyticsLoaded] when successful',
      build: () {
        when(() => mockGetRevenueReport(any())).thenAnswer((_) async => const Right<Failure, RevenueReport>(tRevenue));
        when(() => mockGetInventoryPerformanceReport(any())).thenAnswer((_) async => const Right<Failure, InventoryPerformanceReport>(tInventory));
        when(() => mockGetCustomerActivityReport(any())).thenAnswer((_) async => const Right<Failure, CustomerActivityReport>(tCustomer));
        return cubit;
      },
      act: (AnalyticsCubit cubit) => cubit.loadAnalytics(),
      expect: () => [
        isA<AnalyticsLoading>(),
        const AnalyticsLoaded(
          revenueReport: tRevenue,
          inventoryReport: tInventory,
          customerReport: tCustomer,
        ),
      ],
    );

    blocTest<AnalyticsCubit, AnalyticsState>(
      'should emit [AnalyticsLoading, AnalyticsError] when revenue fails',
      build: () {
        when(() => mockGetRevenueReport(any())).thenAnswer((_) async => const Left<Failure, RevenueReport>(DatabaseFailure('Error')));
        when(() => mockGetInventoryPerformanceReport(any())).thenAnswer((_) async => const Right<Failure, InventoryPerformanceReport>(tInventory));
        when(() => mockGetCustomerActivityReport(any())).thenAnswer((_) async => const Right<Failure, CustomerActivityReport>(tCustomer));
        return cubit;
      },
      act: (AnalyticsCubit cubit) => cubit.loadAnalytics(),
      expect: () => [
        isA<AnalyticsLoading>(),
        const AnalyticsError('Error'),
      ],
    );
  });
}
