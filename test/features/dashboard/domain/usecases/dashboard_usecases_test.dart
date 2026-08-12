import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/dashboard/domain/usecases/dashboard_usecases.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';

class FakeGetRepairs implements GetRepairs {
  List<RepairEntity> repairs = [];
  bool shouldFail = false;

  @override
  Stream<Either<Failure, List<RepairEntity>>> call(NoParams params) {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('')));
    return Stream.value(Right(repairs));
  }
}

class FakeGetPaymentsHistory implements GetPaymentsHistory {
  List<PaymentRecord> payments = [];
  bool shouldFail = false;

  @override
  Stream<Either<Failure, List<PaymentRecord>>> call(NoParams params) {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('')));
    return Stream.value(Right(payments));
  }
}

class FakeGetCustomerDebts implements GetCustomerDebts {
  List<CustomerDebtSummary> debts = [];
  bool shouldFail = false;

  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> call(NoParams params) {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('')));
    return Stream.value(Right(debts));
  }
}

class FakeGetInventoryItems implements GetInventoryItems {
  List<InventoryItemEntity> items = [];
  bool shouldFail = false;

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> call(NoParams params) {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('')));
    return Stream.value(Right(items));
  }
}

void main() {
  group('Dashboard UseCases', () {
    late FakeGetRepairs getRepairs;
    late FakeGetPaymentsHistory getPaymentsHistory;
    late FakeGetCustomerDebts getCustomerDebts;
    late FakeGetInventoryItems getInventoryItems;
    late GetDashboardSummary usecase;

    setUp(() {
      getRepairs = FakeGetRepairs();
      getPaymentsHistory = FakeGetPaymentsHistory();
      getCustomerDebts = FakeGetCustomerDebts();
      getInventoryItems = FakeGetInventoryItems();

      usecase = GetDashboardSummary(
        getRepairs,
        getPaymentsHistory,
        getCustomerDebts,
        getInventoryItems,
      );
    });

    test('combines data correctly for dashboard summary', () async {
      // 1. Setup Repairs (1 pending, 1 completed) -> 1 active
      getRepairs.repairs = [
        RepairEntity(
          id: 1,
          customer: const RepairCustomerInfo(id: 1, name: 'A', phone: '1'),
          bikeModel: 'M1',
          problemDescription: 'P1',
          createdAt: DateTime.now(),
          status: RepairStatus.pending,
          laborCost: 10,
        ),
        RepairEntity(
          id: 2,
          customer: const RepairCustomerInfo(id: 1, name: 'A', phone: '1'),
          bikeModel: 'M2',
          problemDescription: 'P2',
          createdAt: DateTime.now(),
          status: RepairStatus.completed,
          laborCost: 10,
        ),
      ];

      // 2. Setup Payments (1 today, 1 yesterday) -> sum only today's
      final now = DateTime.now();
      getPaymentsHistory.payments = [
        PaymentRecord(
          payment: DebtPaymentInfo(
            id: 1,
            customerId: 1,
            amount: 50,
            paymentDate: now,
          ),
          customer: const DebtCustomerInfo(id: 1, name: 'A', phone: '1'),
        ),
        PaymentRecord(
          payment: DebtPaymentInfo(
            id: 2,
            customerId: 1,
            amount: 30,
            paymentDate: now.subtract(const Duration(days: 1)),
          ),
          customer: const DebtCustomerInfo(id: 1, name: 'A', phone: '1'),
        ),
      ];

      // 3. Setup Debts
      getCustomerDebts.debts = [
        const CustomerDebtSummary(
          customer: DebtCustomerInfo(id: 1, name: 'A', phone: '1'),
          totalDebt: 200,
          totalPaid: 50,
        ), // Remaining: 150
        const CustomerDebtSummary(
          customer: DebtCustomerInfo(id: 2, name: 'B', phone: '2'),
          totalDebt: 100,
          totalPaid: 100,
        ), // Remaining: 0
      ];

      // 4. Setup Inventory (1 low, 1 normal)
      getInventoryItems.items = [
        InventoryItemEntity(
          id: 1,
          name: 'I1',
          quantity: 2,
          minQuantity: 5,
          purchasePrice: 10,
          sellingPrice: 20,
          createdAt: now,
        ), // Low stock
        InventoryItemEntity(
          id: 2,
          name: 'I2',
          quantity: 10,
          minQuantity: 5,
          purchasePrice: 10,
          sellingPrice: 20,
          createdAt: now,
        ), // Normal stock
      ];

      final resultEither = await usecase(NoParams()).first;
      expect(resultEither.isRight(), true);

      final summary = resultEither.getOrElse(() => throw Exception());
      expect(summary.activeRepairs.length, 1);
      expect(summary.todayRevenue, 50.0);
      expect(summary.totalUnpaidDebt, 150.0);
      expect(summary.lowStockAlerts, 1);
    });

    test('returns failure if any dependency fails', () async {
      getRepairs.shouldFail = true;

      final resultEither = await usecase(NoParams()).first;
      expect(resultEither.isLeft(), true);
    });
  });
}
