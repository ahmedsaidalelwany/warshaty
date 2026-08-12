import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:warshaty/features/dashboard/domain/usecases/dashboard_usecases.dart';
import 'package:warshaty/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:warshaty/features/dashboard/presentation/cubit/dashboard_state.dart';

// Since GetDashboardSummary relies on multiple other usecases,
// for testing DashboardCubit we only need to mock GetDashboardSummary itself.
class FakeGetDashboardSummary implements GetDashboardSummary {
  final StreamController<Either<Failure, DashboardSummaryEntity>> controller =
      StreamController.broadcast();
  @override
  Stream<Either<Failure, DashboardSummaryEntity>> call(NoParams params) =>
      controller.stream;
}

void main() {
  group('DashboardCubit', () {
    late FakeGetDashboardSummary getDashboardSummary;
    late DashboardCubit cubit;

    setUp(() {
      getDashboardSummary = FakeGetDashboardSummary();
      cubit = DashboardCubit(getDashboardSummary);
    });

    tearDown(() {
      cubit.close();
      getDashboardSummary.controller.close();
    });

    test('initial state is DashboardInitial', () {
      expect(cubit.state, isA<DashboardInitial>());
    });

    test(
      'loadDashboard emits Loading then Loaded when stream yields data',
      () async {
        final states = <DashboardState>[];
        final subscription = cubit.stream.listen(states.add);

        cubit.loadDashboard();

        const summary = DashboardSummaryEntity(
          activeRepairs: [],
          todayRevenue: 100,
          totalUnpaidDebt: 50,
          lowStockAlerts: 0,
        );

        getDashboardSummary.controller.add(const Right(summary));

        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(states.any((s) => s is DashboardLoading), true);
        expect(states.last, isA<DashboardLoaded>());

        final loaded = states.last as DashboardLoaded;
        expect(loaded.summary.todayRevenue, 100);

        await subscription.cancel();
      },
    );

    test('loadDashboard emits Error when stream fails', () async {
      final states = <DashboardState>[];
      final subscription = cubit.stream.listen(states.add);

      cubit.loadDashboard();

      getDashboardSummary.controller.add(
        const Left(DatabaseFailure('Dashboard Error')),
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states.last, isA<DashboardError>());
      expect((states.last as DashboardError).message, 'Dashboard Error');

      await subscription.cancel();
    });
  });
}
