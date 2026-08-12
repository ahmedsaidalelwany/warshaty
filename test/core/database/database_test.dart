import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/debts/data/datasources/debts_local_data_source.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (db) {
          db.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('customers can be inserted and retrieved', () async {
    final customer = CustomersCompanion.insert(
      name: 'Ahmed',
      phone: '01000000',
    );

    final id = await database.into(database.customers).insert(customer);
    expect(id, isPositive);

    final customers = await database.select(database.customers).get();
    expect(customers.length, 1);
    expect(customers.first.name, 'Ahmed');
  });

  test('inventory items can be inserted and retrieved', () async {
    final item = InventoryCompanion.insert(
      name: 'Engine Oil',
      quantity: const Value(10),
      purchasePrice: const Value(20),
      sellingPrice: const Value(30),
    );

    final id = await database.into(database.inventory).insert(item);
    expect(id, isPositive);

    final items = await database.select(database.inventory).get();
    expect(items.length, 1);
    expect(items.first.name, 'Engine Oil');
  });

  test('deleting a customer cascades to repairs and payments', () async {
    // Insert Customer
    final customerId = await database
        .into(database.customers)
        .insert(CustomersCompanion.insert(name: 'Ali', phone: '123'));

    // Insert Repair
    await database
        .into(database.repairs)
        .insert(
          RepairsCompanion.insert(
            customerId: customerId,
            bikeModel: 'Honda',
            problemDescription: 'Fix tires',
          ),
        );

    // Insert Payment
    await database
        .into(database.payments)
        .insert(PaymentsCompanion.insert(customerId: customerId, amount: 50));

    // Ensure they exist
    expect(await database.select(database.repairs).get(), isNotEmpty);
    expect(await database.select(database.payments).get(), isNotEmpty);

    // Delete customer
    await (database.delete(
      database.customers,
    )..where((t) => t.id.equals(customerId))).go();

    // Verify cascade delete
    final repairs = await database.select(database.repairs).get();
    final payments = await database.select(database.payments).get();

    expect(repairs, isEmpty, reason: 'Repairs should be cascade deleted');
    expect(payments, isEmpty, reason: 'Payments should be cascade deleted');
  });

  test(
    'foreign key constraint prevents invalid customer_id in repair',
    () async {
      // Attempt to insert repair with invalid customer ID
      try {
        await database
            .into(database.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: 999, // Non-existent
                bikeModel: 'Yamaha',
                problemDescription: 'Test',
              ),
            );
        fail('Should have thrown an exception due to foreign key constraint');
      } catch (e) {
        expect(e.toString().contains('FOREIGN KEY constraint failed'), true);
      }
    },
  );

  test(
    'Critical E2E flow: Customer -> Repair -> Schedule -> Confirm -> Delete Payment -> Delete Customer',
    () async {
      // 1. Create Customer
      final customerId = await database
          .into(database.customers)
          .insert(
            CustomersCompanion.insert(name: 'John Doe', phone: '0123456789'),
          );

      // 2. Create Repair = 1000
      final repairId = await database
          .into(database.repairs)
          .insert(
            RepairsCompanion.insert(
              customerId: customerId,
              bikeModel: 'Model X',
              bikePlate: const Value('123-ABC'),
              problemDescription: 'Broken',
              totalCost: const Value(1000.0),
              paidAmount: const Value(0.0),
              remainingAmount: const Value(1000.0),
            ),
          );

      // 3. Schedule 500
      final scheduledPaymentId = await database
          .into(database.scheduledPayments)
          .insert(
            ScheduledPaymentsCompanion.insert(
              customerId: customerId,
              repairId: Value(repairId),
              amount: 500.0,
              dueDate: DateTime.now().add(const Duration(days: 7)),
              status: const Value('scheduled'),
            ),
          );

      // Verify Scheduled State
      var repair = await (database.select(
        database.repairs,
      )..where((t) => t.id.equals(repairId))).getSingle();
      var scheduled = await (database.select(
        database.scheduledPayments,
      )..where((t) => t.id.equals(scheduledPaymentId))).getSingle();

      expect(repair.remainingAmount, 1000.0);
      expect(repair.paidAmount, 0.0);
      expect(scheduled.amount, 500.0);
      expect(scheduled.status, 'scheduled');

      // 4. Confirm scheduled payment
      final debtsDataSource = DebtsLocalDataSourceImpl(database);
      await debtsDataSource.confirmScheduledPayment(scheduledPaymentId);

      // Verify Confirmed State
      repair = await (database.select(
        database.repairs,
      )..where((t) => t.id.equals(repairId))).getSingle();
      scheduled = await (database.select(
        database.scheduledPayments,
      )..where((t) => t.id.equals(scheduledPaymentId))).getSingle();
      final payments = await (database.select(
        database.payments,
      )..where((t) => t.customerId.equals(customerId))).get();

      expect(repair.remainingAmount, 500.0);
      expect(repair.paidAmount, 500.0);
      expect(scheduled.status, 'paid');
      expect(payments.length, 1);
      expect(payments.first.amount, 500.0);

      // 5. Delete payment
      await debtsDataSource.deletePayment(payments.first.id);

      // Verify Delete Payment State
      repair = await (database.select(
        database.repairs,
      )..where((t) => t.id.equals(repairId))).getSingle();
      expect(repair.remainingAmount, 1000.0);
      expect(repair.paidAmount, 0.0);

      // 6. Delete customer
      await (database.delete(
        database.customers,
      )..where((t) => t.id.equals(customerId))).go();

      // Verify Customer Deletion (Cascades)
      final customerCheck = await (database.select(
        database.customers,
      )..where((t) => t.id.equals(customerId))).getSingleOrNull();
      final repairCheck = await (database.select(
        database.repairs,
      )..where((t) => t.customerId.equals(customerId))).get();
      final paymentsCheck = await (database.select(
        database.payments,
      )..where((t) => t.customerId.equals(customerId))).get();
      final scheduledCheck = await (database.select(
        database.scheduledPayments,
      )..where((t) => t.customerId.equals(customerId))).get();

      expect(customerCheck, null);
      expect(repairCheck, isEmpty);
      expect(paymentsCheck, isEmpty);
      expect(scheduledCheck, isEmpty);
    },
  );
}
