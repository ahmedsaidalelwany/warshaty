import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/customers/data/datasources/customers_local_data_source.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/debts/data/datasources/debts_local_data_source.dart';

void main() {
  late AppDatabase db;
  late CustomersLocalDataSourceImpl customerSource;
  late DebtsLocalDataSourceImpl debtSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    customerSource = CustomersLocalDataSourceImpl(db);
    debtSource = DebtsLocalDataSourceImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('Complete End-to-End Financial Propagation Flow', () async {
    // 1. Create Customer
    final customerId = await customerSource.add(
      const CustomerParams(
        name: 'Financial Test Customer',
        phone: '0100000000',
      ),
    );

    // 2. Create Repair for 1000 EGP
    final repairId = await db
        .into(db.repairs)
        .insert(
          RepairsCompanion.insert(
            customerId: customerId,
            bikeModel: 'Yamaha R6',
            problemDescription: 'Brake Pad Replacement',
            totalCost: const Value(1000.0),
            paidAmount: const Value(0.0),
            remainingAmount: const Value(1000.0),
          ),
        );

    var customerDebt = await customerSource.getDebt(customerId);
    var repairs = await customerSource.getCustomerRepairs(customerId);
    expect(customerDebt, 1000.0);
    expect(repairs.first.remainingAmount, 1000.0);

    // 3. Record General Payment = 400 EGP
    await debtSource.recordGeneralPayment(customerId, 400.0, 'Partial Payment');

    customerDebt = await customerSource.getDebt(customerId);
    repairs = await customerSource.getCustomerRepairs(customerId);
    var payments = await customerSource.getCustomerPayments(customerId);

    expect(customerDebt, 600.0);
    expect(repairs.first.remainingAmount, 600.0);
    expect(payments.length, 1);
    expect(payments.first.amount, 400.0);

    // 4. Delete the 400 EGP Payment
    final paymentId = payments.first.id;
    await debtSource.deletePayment(paymentId);

    customerDebt = await customerSource.getDebt(customerId);
    repairs = await customerSource.getCustomerRepairs(customerId);
    payments = await customerSource.getCustomerPayments(customerId);

    expect(customerDebt, 1000.0);
    expect(repairs.first.remainingAmount, 1000.0);
    expect(payments.length, 0);

    // 5. Schedule a Payment = 500 EGP
    final dueDate = DateTime.now().add(const Duration(days: 3));
    await debtSource.schedulePayment(
      customerId,
      repairId,
      500.0,
      dueDate,
      'Installment 1',
    );

    customerDebt = await customerSource.getDebt(customerId);
    var scheduled = await debtSource.getScheduledPaymentsByCustomer(customerId);
    expect(
      customerDebt,
      1000.0,
    ); // Scheduled payment MUST NOT reduce actual debt before confirmation
    expect(scheduled.length, 1);
    expect(scheduled.first.status.name, 'scheduled');

    // 6. Confirm Scheduled Payment
    final scheduledId = scheduled.first.id;
    await debtSource.confirmScheduledPayment(scheduledId);

    customerDebt = await customerSource.getDebt(customerId);
    repairs = await customerSource.getCustomerRepairs(customerId);
    payments = await customerSource.getCustomerPayments(customerId);
    scheduled = await debtSource.getScheduledPaymentsByCustomer(customerId);

    expect(customerDebt, 500.0);
    expect(repairs.first.remainingAmount, 500.0);
    expect(payments.length, 1);
    expect(payments.first.amount, 500.0);
    expect(scheduled.first.status.name, 'paid');
    expect(scheduled.first.paidAt, isNotNull);
  });
}
