import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/customers/data/datasources/customers_local_data_source.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

void main() {
  late AppDatabase db;
  late CustomersLocalDataSourceImpl dataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = CustomersLocalDataSourceImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'Customer delete removes customer, repairs, parts, payments, scheduled payments with ZERO orphans',
    () async {
      // 1. Create a customer
      final customerId = await dataSource.add(
        const CustomerParams(name: 'Test Customer', phone: '0123456789'),
      );

      // 2. Create a repair with parts and payments
      final repairId = await db
          .into(db.repairs)
          .insert(
            RepairsCompanion.insert(
              customerId: customerId,
              bikeModel: 'Honda CBR',
              problemDescription: 'Engine Knock',
              totalCost: const Value(1000.0),
              paidAmount: const Value(400.0),
              remainingAmount: const Value(600.0),
            ),
          );

      await db
          .into(db.repairParts)
          .insert(
            RepairPartsCompanion.insert(
              repairId: repairId,
              partName: 'Oil Filter',
              quantity: const Value(1),
              unitPrice: const Value(100.0),
              totalPrice: const Value(100.0),
            ),
          );

      await db
          .into(db.payments)
          .insert(
            PaymentsCompanion.insert(
              customerId: customerId,
              repairId: Value(repairId),
              amount: 400.0,
            ),
          );

      await db
          .into(db.scheduledPayments)
          .insert(
            ScheduledPaymentsCompanion.insert(
              customerId: customerId,
              repairId: Value(repairId),
              amount: 600.0,
              dueDate: DateTime.now().add(const Duration(days: 7)),
            ),
          );

      // Verify initial counts
      expect((await db.select(db.customers).get()).length, 1);
      expect((await db.select(db.repairs).get()).length, 1);
      expect((await db.select(db.repairParts).get()).length, 1);
      expect((await db.select(db.payments).get()).length, 1);
      expect((await db.select(db.scheduledPayments).get()).length, 1);

      // 3. Perform Customer Delete
      await dataSource.delete(customerId);

      // 4. Verify ZERO orphans remaining
      expect((await db.select(db.customers).get()).length, 0);
      expect((await db.select(db.repairs).get()).length, 0);
      expect((await db.select(db.repairParts).get()).length, 0);
      expect((await db.select(db.payments).get()).length, 0);
      expect((await db.select(db.scheduledPayments).get()).length, 0);
    },
  );
}
