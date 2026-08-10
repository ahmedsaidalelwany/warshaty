import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';
import '../../../core/database/app_database.dart';
import '../../customers/domain/entities/customer_entity.dart';
import '../../repairs/domain/entities/repair_entity.dart';
import '../../repairs/domain/entities/repair_status.dart';
import '../domain/entities/debt_entity.dart';
import '../domain/repositories/debt_repository.dart';

class DebtRepositoryImpl implements DebtRepository {
  final AppDatabase _db;

  DebtRepositoryImpl(this._db);

  CustomerEntity _mapCustomer(Customer c) {
    return CustomerEntity(
      id: c.id,
      name: c.name,
      phone: c.phone,
      address: c.address,
      notes: c.notes,
      createdAt: c.createdAt,
    );
  }

  PaymentEntity _mapPayment(Payment p) {
    return PaymentEntity(
      id: p.id,
      customerId: p.customerId,
      repairId: p.repairId,
      amount: p.amount,
      paymentDate: p.paymentDate,
      notes: p.notes,
    );
  }

  RepairEntity _mapRepair(Repair r, CustomerEntity c) {
    return RepairEntity(
      id: r.id,
      customer: c,
      bikeModel: r.bikeModel,
      bikePlate: r.bikePlate,
      problemDescription: r.problemDescription,
      notes: r.notes,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      status: RepairStatus.fromString(r.status),
      laborCost: r.laborCost,
    );
  }

  @override
  Stream<List<CustomerDebtSummary>> watchCustomerDebts() {
    final customersStream = _db.select(_db.customers).watch();
    final repairsStream = _db.select(_db.repairs).watch();

    return Rx.combineLatest2(
      customersStream,
      repairsStream,
      (List<Customer> customers, List<Repair> repairs) {
        final Map<int, double> totalDebtMap = {};
        final Map<int, double> totalPaidMap = {};

        for (var c in customers) {
          totalDebtMap[c.id] = 0.0;
          totalPaidMap[c.id] = 0.0;
        }

        for (var r in repairs) {
          if (totalDebtMap.containsKey(r.customerId)) {
            totalDebtMap[r.customerId] = totalDebtMap[r.customerId]! + r.totalCost;
            totalPaidMap[r.customerId] = totalPaidMap[r.customerId]! + r.paidAmount;
          }
        }

        return customers.map((c) {
          return CustomerDebtSummary(
            customer: _mapCustomer(c),
            totalDebt: totalDebtMap[c.id] ?? 0.0,
            totalPaid: totalPaidMap[c.id] ?? 0.0,
          );
        }).toList();
      },
    );
  }

  @override
  Stream<List<PaymentRecord>> watchPaymentsHistory() {
    final paymentsQuery = _db.select(_db.payments).join([
      innerJoin(_db.customers, _db.customers.id.equalsExp(_db.payments.customerId)),
      leftOuterJoin(_db.repairs, _db.repairs.id.equalsExp(_db.payments.repairId)),
    ])..orderBy([OrderingTerm(expression: _db.payments.paymentDate, mode: OrderingMode.desc)]);

    return paymentsQuery.watch().map((rows) {
      return rows.map((row) {
        final payment = row.readTable(_db.payments);
        final customer = row.readTable(_db.customers);
        final repair = row.readTableOrNull(_db.repairs);

        final customerEntity = _mapCustomer(customer);

        return PaymentRecord(
          payment: _mapPayment(payment),
          customer: customerEntity,
          repair: repair != null ? _mapRepair(repair, customerEntity) : null,
        );
      }).toList();
    });
  }

  @override
  Future<void> recordGeneralPayment(int customerId, double amount, String? notes) async {
    if (amount <= 0) return;

    await _db.transaction(() async {
      await _db.into(_db.payments).insert(PaymentsCompanion(
        customerId: Value(customerId),
        repairId: const Value(null), // General payment, not linked to specific repair
        amount: Value(amount),
        paymentDate: Value(DateTime.now()),
        notes: Value(notes),
      ));

      // We need to distribute this payment among unpaid repairs for this customer
      final unpaidRepairs = await (_db.select(_db.repairs)
            ..where((t) => t.customerId.equals(customerId) & t.remainingAmount.isBiggerThan(const Constant(0)))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc)]))
          .get();

      double remainingPayment = amount;

      for (var r in unpaidRepairs) {
        if (remainingPayment <= 0) break;

        final amountToApply = remainingPayment >= r.remainingAmount ? r.remainingAmount : remainingPayment;
        final newPaid = r.paidAmount + amountToApply;
        final newRemaining = (r.totalCost - newPaid).clamp(0.0, 999999.0);

        await _db.update(_db.repairs).replace(r.copyWith(
          paidAmount: newPaid,
          remainingAmount: newRemaining,
        ));

        remainingPayment -= amountToApply;
      }
    });
  }
}
