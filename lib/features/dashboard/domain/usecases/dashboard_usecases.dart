import 'package:dartz/dartz.dart';
import 'package:rxdart/rxdart.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';

class GetDashboardSummary
    implements StreamUseCase<DashboardSummaryEntity, NoParams> {
  GetDashboardSummary(
    this._getRepairs,
    this._getPaymentsHistory,
    this._getCustomerDebts,
    this._getInventoryItems,
  );
  final GetRepairs _getRepairs;
  final GetPaymentsHistory _getPaymentsHistory;
  final GetCustomerDebts _getCustomerDebts;
  final GetInventoryItems _getInventoryItems;

  @override
  Stream<Either<Failure, DashboardSummaryEntity>> call(NoParams params) {
    return Rx.combineLatest4(
      _getRepairs(NoParams()),
      _getPaymentsHistory(NoParams()),
      _getCustomerDebts(NoParams()),
      _getInventoryItems(NoParams()),
      (repairsEither, paymentsEither, debtsEither, inventoryEither) {
        if (repairsEither.isLeft())
          return repairsEither.fold(Left.new, (_) => throw Exception());
        if (paymentsEither.isLeft())
          return paymentsEither.fold(Left.new, (_) => throw Exception());
        if (debtsEither.isLeft())
          return debtsEither.fold(Left.new, (_) => throw Exception());
        if (inventoryEither.isLeft())
          return inventoryEither.fold(Left.new, (_) => throw Exception());

        final repairs = repairsEither.getOrElse(() => []);
        final payments = paymentsEither.getOrElse(() => []);
        final debts = debtsEither.getOrElse(() => []);
        final inventory = inventoryEither.getOrElse(() => []);

        final activeRepairs = repairs
            .where(
              (r) =>
                  r.status.name != 'completed' && r.status.name != 'delivered',
            )
            .toList();

        final now = DateTime.now();
        final todayRevenue = payments
            .where((p) {
              return p.payment.paymentDate.year == now.year &&
                  p.payment.paymentDate.month == now.month &&
                  p.payment.paymentDate.day == now.day;
            })
            .fold<double>(0, (sum, p) => sum + p.payment.amount);

        final totalUnpaidDebt = debts
            .where((d) => d.remainingBalance > 0)
            .fold<double>(0, (sum, d) => sum + d.remainingBalance);

        final lowStockAlerts = inventory
            .where((i) => i.quantity <= i.minQuantity)
            .length;

        return Right(
          DashboardSummaryEntity(
            activeRepairs: activeRepairs,
            todayRevenue: todayRevenue,
            totalUnpaidDebt: totalUnpaidDebt,
            lowStockAlerts: lowStockAlerts,
          ),
        );
      },
    );
  }
}
