import 'dart:async';

import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/features/debts/data/models/debt_model.dart';
import 'package:warshaty/features/debts/data/models/scheduled_payment_model.dart';

abstract class DebtsLocalDataSource {
  Stream<List<CustomerDebtSummaryModel>> watchCustomerDebts();
  Stream<List<PaymentRecordModel>> watchPaymentsHistory();
  Stream<List<ScheduledPaymentModel>> watchScheduledPayments();
  Future<List<PaymentRecordModel>> getPaymentsByCustomer(int customerId);
  Future<void> recordGeneralPayment(
    int customerId,
    double amount,
    String? notes,
  );
  Future<List<ScheduledPaymentModel>> getScheduledPaymentsByCustomer(
    int customerId,
  );
  Future<void> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  );
  Future<void> confirmScheduledPayment(int scheduledPaymentId);
  Future<void> deletePayment(int paymentId);
}

class DebtsLocalDataSourceImpl implements DebtsLocalDataSource {
  DebtsLocalDataSourceImpl(this._db, [this._widgetSyncService]);
  final AppDatabase _db;
  final WidgetSyncService? _widgetSyncService;

  DebtCustomerInfoModel _mapCustomer(Customer c) {
    return DebtCustomerInfoModel(id: c.id, name: c.name, phone: c.phone);
  }

  DebtPaymentInfoModel _mapPayment(Payment p) {
    return DebtPaymentInfoModel(
      id: p.id,
      customerId: p.customerId,
      repairId: p.repairId,
      amount: p.amount,
      paymentDate: p.paymentDate,
      notes: p.notes,
    );
  }

  DebtRepairInfoModel _mapRepair(Repair r) {
    return DebtRepairInfoModel(
      id: r.id,
      bikeModel: r.bikeModel,
      bikePlate: r.bikePlate,
      totalCost: r.totalCost,
    );
  }

  @override
  Stream<List<CustomerDebtSummaryModel>> watchCustomerDebts() {
    final customersStream = _db.select(_db.customers).watch();
    final repairsStream = _db.select(_db.repairs).watch();

    return Rx.combineLatest2(customersStream, repairsStream, (
      List<Customer> customers,
      List<Repair> repairs,
    ) {
      final totalDebtMap = <int, double>{};
      final totalPaidMap = <int, double>{};

      for (final c in customers) {
        totalDebtMap[c.id] = 0.0;
        totalPaidMap[c.id] = 0.0;
      }

      for (final r in repairs) {
        if (totalDebtMap.containsKey(r.customerId)) {
          totalDebtMap[r.customerId] =
              totalDebtMap[r.customerId]! + r.totalCost;
          totalPaidMap[r.customerId] =
              totalPaidMap[r.customerId]! + r.paidAmount;
        }
      }

      return customers.map((c) {
        return CustomerDebtSummaryModel(
          customer: _mapCustomer(c),
          totalDebt: totalDebtMap[c.id] ?? 0.0,
          totalPaid: totalPaidMap[c.id] ?? 0.0,
        );
      }).toList();
    });
  }

  @override
  Stream<List<PaymentRecordModel>> watchPaymentsHistory() {
    final paymentsQuery =
        _db.select(_db.payments).join([
          innerJoin(
            _db.customers,
            _db.customers.id.equalsExp(_db.payments.customerId),
          ),
          leftOuterJoin(
            _db.repairs,
            _db.repairs.id.equalsExp(_db.payments.repairId),
          ),
        ])..orderBy([
          OrderingTerm(
            expression: _db.payments.paymentDate,
            mode: OrderingMode.desc,
          ),
        ]);

    return paymentsQuery.watch().map((rows) {
      return rows.map((row) {
        final payment = row.readTable(_db.payments);
        final customer = row.readTable(_db.customers);
        final repair = row.readTableOrNull(_db.repairs);

        return PaymentRecordModel(
          payment: _mapPayment(payment),
          customer: _mapCustomer(customer),
          repair: repair != null ? _mapRepair(repair) : null,
        );
      }).toList();
    });
  }

  @override
  Stream<List<ScheduledPaymentModel>> watchScheduledPayments() {
    final query = _db.select(_db.scheduledPayments)
      ..orderBy([
        (t) => OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
      ]);
    return query.watch().map(
      (rows) => rows.map(ScheduledPaymentModel.fromDb).toList(),
    );
  }

  @override
  Future<void> recordGeneralPayment(
    int customerId,
    double amount,
    String? notes,
  ) async {
    if (amount <= 0) return;

    await _db.transaction(() async {
      await _db
          .into(_db.payments)
          .insert(
            PaymentsCompanion(
              customerId: Value(customerId),
              repairId: const Value(null),
              amount: Value(amount),
              paymentDate: Value(DateTime.now()),
              notes: Value(notes),
            ),
          );

      final unpaidRepairs =
          await (_db.select(_db.repairs)
                ..where(
                  (t) =>
                      t.customerId.equals(customerId) &
                      t.remainingAmount.isBiggerThan(const Constant(0)),
                )
                ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
              .get();

      var remainingPayment = amount;

      // Note: Writing directly to the repairs table here is a pragmatic exception
      // for atomicity within the same transaction, rather than an architectural rule.
      // Normally, cross-feature orchestration should happen via UseCases, or by injecting
      // the target feature's DataSource (as done with Inventory in Repairs).
      for (final r in unpaidRepairs) {
        if (remainingPayment <= 0) break;

        final amountToApply = remainingPayment >= r.remainingAmount
            ? r.remainingAmount
            : remainingPayment;
        final newPaid = r.paidAmount + amountToApply;
        final newRemaining = (r.totalCost - newPaid).clamp(0.0, 999999.0);

        await _db
            .update(_db.repairs)
            .replace(
              r.copyWith(paidAmount: newPaid, remainingAmount: newRemaining),
            );

        remainingPayment -= amountToApply;
      }
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<List<PaymentRecordModel>> getPaymentsByCustomer(int customerId) async {
    final paymentsQuery =
        _db.select(_db.payments).join([
            innerJoin(
              _db.customers,
              _db.customers.id.equalsExp(_db.payments.customerId),
            ),
            leftOuterJoin(
              _db.repairs,
              _db.repairs.id.equalsExp(_db.payments.repairId),
            ),
          ])
          ..where(_db.payments.customerId.equals(customerId))
          ..orderBy([
            OrderingTerm(
              expression: _db.payments.paymentDate,
              mode: OrderingMode.desc,
            ),
          ]);

    final rows = await paymentsQuery.get();

    return rows.map((row) {
      final payment = row.readTable(_db.payments);
      final customer = row.readTable(_db.customers);
      final repair = row.readTableOrNull(_db.repairs);

      return PaymentRecordModel(
        payment: _mapPayment(payment),
        customer: _mapCustomer(customer),
        repair: repair != null ? _mapRepair(repair) : null,
      );
    }).toList();
  }

  @override
  Future<List<ScheduledPaymentModel>> getScheduledPaymentsByCustomer(
    int customerId,
  ) async {
    final rows =
        await (_db.select(_db.scheduledPayments)
              ..where((t) => t.customerId.equals(customerId))
              ..orderBy([
                (t) =>
                    OrderingTerm(expression: t.dueDate, mode: OrderingMode.asc),
              ]))
            .get();

    return rows.map(ScheduledPaymentModel.fromDb).toList();
  }

  @override
  Future<void> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  ) async {
    await _db
        .into(_db.scheduledPayments)
        .insert(
          ScheduledPaymentsCompanion(
            customerId: Value(customerId),
            repairId: Value(repairId),
            amount: Value(amount),
            dueDate: Value(dueDate),
            notes: Value(notes),
          ),
        );
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<void> confirmScheduledPayment(int scheduledPaymentId) async {
    await _db.transaction(() async {
      final scheduled = await (_db.select(
        _db.scheduledPayments,
      )..where((t) => t.id.equals(scheduledPaymentId))).getSingleOrNull();

      if (scheduled == null ||
          scheduled.status == 'paid' ||
          scheduled.status == 'cancelled') {
        return;
      }

      await _db
          .update(_db.scheduledPayments)
          .replace(
            scheduled.copyWith(status: 'paid', paidAt: Value(DateTime.now())),
          );

      await recordGeneralPayment(
        scheduled.customerId,
        scheduled.amount,
        'Confirmed Scheduled Payment: ${scheduled.notes ?? ''}',
      );
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<void> deletePayment(int paymentId) async {
    await _db.transaction(() async {
      final payment = await (_db.select(
        _db.payments,
      )..where((t) => t.id.equals(paymentId))).getSingleOrNull();
      if (payment == null) return;

      if (payment.repairId != null) {
        final repair = await (_db.select(
          _db.repairs,
        )..where((t) => t.id.equals(payment.repairId!))).getSingleOrNull();
        if (repair != null) {
          final newPaid = (repair.paidAmount - payment.amount).clamp(
            0.0,
            999999.0,
          );
          final newRemaining = (repair.totalCost - newPaid).clamp(
            0.0,
            999999.0,
          );
          await _db
              .update(_db.repairs)
              .replace(
                repair.copyWith(
                  paidAmount: newPaid,
                  remainingAmount: newRemaining,
                ),
              );
        }
      } else {
        // Reverse a general payment
        final paidRepairs =
            await (_db.select(_db.repairs)
                  ..where(
                    (t) =>
                        t.customerId.equals(payment.customerId) &
                        t.paidAmount.isBiggerThan(const Constant(0)),
                  )
                  ..orderBy([
                    (t) => OrderingTerm(
                      expression: t.createdAt,
                      mode: OrderingMode.desc,
                    ),
                  ]))
                .get();

        var remainingToReverse = payment.amount;
        for (final r in paidRepairs) {
          if (remainingToReverse <= 0) break;

          final amountToReverse = remainingToReverse >= r.paidAmount
              ? r.paidAmount
              : remainingToReverse;
          final newPaid = (r.paidAmount - amountToReverse).clamp(0.0, 999999.0);
          final newRemaining = (r.totalCost - newPaid).clamp(0.0, 999999.0);

          await _db
              .update(_db.repairs)
              .replace(
                r.copyWith(paidAmount: newPaid, remainingAmount: newRemaining),
              );

          remainingToReverse -= amountToReverse;
        }
      }

      await (_db.delete(
        _db.payments,
      )..where((t) => t.id.equals(paymentId))).go();
    });
    await _widgetSyncService?.syncWidget();
  }
}
