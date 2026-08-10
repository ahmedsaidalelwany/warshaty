import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/backup_service.dart';

class CustomerDebtSummary {
  final Customer customer;
  final double totalDebt;
  final double totalPaid;
  final double remainingBalance;

  CustomerDebtSummary({
    required this.customer,
    required this.totalDebt,
    required this.totalPaid,
    required this.remainingBalance,
  });
}

class PaymentWithCustomer {
  final Payment payment;
  final Customer customer;

  PaymentWithCustomer({required this.payment, required this.customer});
}

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  return DebtRepository(ref.watch(databaseProvider));
});

final customerDebtsStreamProvider = StreamProvider<List<CustomerDebtSummary>>((ref) {
  return ref.watch(debtRepositoryProvider).watchCustomerDebts();
});

final paymentsStreamProvider = StreamProvider<List<PaymentWithCustomer>>((ref) {
  return ref.watch(debtRepositoryProvider).watchAllPayments();
});

class DebtRepository {
  final AppDatabase _db;

  DebtRepository(this._db);

  Stream<List<CustomerDebtSummary>> watchCustomerDebts() async* {
    yield await _calculateDebts();
    await for (final _ in _db.tableUpdates(const TableUpdateQuery.any())) {
      yield await _calculateDebts();
    }
  }

  Future<List<CustomerDebtSummary>> _calculateDebts() async {
    final customers = await (_db.select(_db.customers)).get();
    final list = <CustomerDebtSummary>[];

    for (final c in customers) {
      final repairs = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(c.id))).get();
      final totalDebt = repairs.fold(0.0, (sum, r) => sum + r.totalCost);
      final totalPaidOnRepairs = repairs.fold(0.0, (sum, r) => sum + r.paidAmount);
      
      final allPayments = await (_db.select(_db.payments)..where((t) => t.customerId.equals(c.id))).get();
      final totalPaid = allPayments.fold(0.0, (sum, p) => sum + p.amount);

      final remaining = (totalDebt - totalPaid).clamp(0.0, 999999.0);

      if (remaining > 0 || repairs.isNotEmpty) {
        list.add(CustomerDebtSummary(
          customer: c,
          totalDebt: totalDebt,
          totalPaid: totalPaid > totalPaidOnRepairs ? totalPaid : totalPaidOnRepairs,
          remainingBalance: remaining,
        ));
      }
    }
    list.sort((a, b) => b.remainingBalance.compareTo(a.remainingBalance));
    return list;
  }

  Stream<List<PaymentWithCustomer>> watchAllPayments() {
    final query = _db.select(_db.payments).join([
      innerJoin(_db.customers, _db.customers.id.equalsExp(_db.payments.customerId)),
    ])..orderBy([OrderingTerm.desc(_db.payments.paymentDate)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return PaymentWithCustomer(
          payment: row.readTable(_db.payments),
          customer: row.readTable(_db.customers),
        );
      }).toList();
    });
  }

  Future<void> recordGeneralPayment({
    required int customerId,
    required double amount,
    String? notes,
  }) async {
    await _db.transaction(() async {
      await _db.into(_db.payments).insert(PaymentsCompanion.insert(
        customerId: customerId,
        amount: amount,
        paymentDate: Value(DateTime.now()),
        notes: Value(notes),
      ));

      // Distribute payment across unpaid repairs for customer
      final unpaidRepairs = await (_db.select(_db.repairs)
            ..where((t) => t.customerId.equals(customerId) & t.remainingAmount.isBiggerThanValue(0))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

      double remainingToDistribute = amount;
      for (final repair in unpaidRepairs) {
        if (remainingToDistribute <= 0) break;
        final payForThis = remainingToDistribute.clamp(0.0, repair.remainingAmount);
        final newPaid = repair.paidAmount + payForThis;
        final newRem = (repair.totalCost - newPaid).clamp(0.0, 999999.0);

        await _db.update(_db.repairs).replace(
          repair.copyWith(
            paidAmount: newPaid,
            remainingAmount: newRem,
            updatedAt: Value(DateTime.now()),
          ),
        );

        remainingToDistribute -= payForThis;
      }
    });
  }
}
