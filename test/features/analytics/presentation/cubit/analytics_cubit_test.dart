import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';
import 'package:warshaty/features/analytics/domain/usecases/analytics_usecases.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_state.dart';

class FakeGetRevenueReport implements GetRevenueReport {
  bool shouldThrow = false;
  @override
  Future<Either<Failure, RevenueReport>> call(DateRange params) async {
    if (shouldThrow) return const Left(DatabaseFailure('Error'));
    return const Right(RevenueReport(points: [], totalRevenue: 0));
  }
}

class FakeGetInventoryPerformanceReport
    implements GetInventoryPerformanceReport {
  @override
  Future<Either<Failure, InventoryPerformanceReport>> call(
    NoParams params,
  ) async {
    return const Right(InventoryPerformanceReport(items: []));
  }
}

class FakeGetCustomerActivityReport implements GetCustomerActivityReport {
  @override
  Future<Either<Failure, CustomerActivityReport>> call(NoParams params) async {
    return const Right(CustomerActivityReport(customers: []));
  }
}

void main() {
  late AnalyticsCubit cubit;
  late FakeGetRevenueReport fakeGetRevenueReport;
  late FakeGetInventoryPerformanceReport fakeGetInventoryPerformanceReport;
  late FakeGetCustomerActivityReport fakeGetCustomerActivityReport;

  setUp(() {
    fakeGetRevenueReport = FakeGetRevenueReport();
    fakeGetInventoryPerformanceReport = FakeGetInventoryPerformanceReport();
    fakeGetCustomerActivityReport = FakeGetCustomerActivityReport();

    cubit = AnalyticsCubit(
      fakeGetRevenueReport,
      fakeGetInventoryPerformanceReport,
      fakeGetCustomerActivityReport,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('AnalyticsCubit', () {
    test('initial state is AnalyticsInitial', () {
      expect(cubit.state, isA<AnalyticsInitial>());
    });

    test('loadAnalytics emits Loading then Loaded when successful', () async {
      final states = <AnalyticsState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadAnalytics();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states.any((s) => s is AnalyticsLoading), true);
      expect(states.last, isA<AnalyticsLoaded>());

      final loaded = states.last as AnalyticsLoaded;
      expect(loaded.revenueReport.totalRevenue, 0.0);

      await subscription.cancel();
    });

    test('loadAnalytics emits Loading then Error when revenue fails', () async {
      final states = <AnalyticsState>[];
      final subscription = cubit.stream.listen(states.add);

      fakeGetRevenueReport.shouldThrow = true;

      await cubit.loadAnalytics();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states.last, isA<AnalyticsError>());
      expect((states.last as AnalyticsError).message, 'Error');

      await subscription.cancel();
    });
  });
}
