import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/services/backup_service.dart';

void main() {
  late AppDatabase db;
  late BackupServiceImpl backupService;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    backupService = BackupServiceImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('Backup and Restore Cycle', () async {
    // 1. Insert some dummy data
    final customerId = await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(
            name: 'Test Customer',
            phone: '1234567890',
            createdAt: Value(DateTime.now()),
          ),
        );

    await db
        .into(db.inventory)
        .insert(
          InventoryCompanion.insert(
            name: 'Test Part',
            quantity: const Value(10),
            purchasePrice: const Value(5),
            sellingPrice: const Value(10),
            createdAt: Value(DateTime.now()),
          ),
        );

    final repairId = await db
        .into(db.repairs)
        .insert(
          RepairsCompanion.insert(
            customerId: customerId,
            bikeModel: 'Yamaha',
            problemDescription: 'Fix engine',
            status: const Value('pending'),
            laborCost: const Value(50),
            partsCost: const Value(10),
            totalCost: const Value(60),
            paidAmount: const Value(0),
            remainingAmount: const Value(60),
            createdAt: Value(DateTime.now()),
          ),
        );

    await db
        .into(db.repairParts)
        .insert(
          RepairPartsCompanion.insert(
            repairId: repairId,
            partName: 'Test Part',
            quantity: const Value(1),
            unitPrice: const Value(10),
            totalPrice: const Value(10),
          ),
        );

    await db
        .into(db.payments)
        .insert(
          PaymentsCompanion.insert(
            customerId: customerId,
            amount: 20,
            paymentDate: Value(DateTime.now()),
          ),
        );

    // 2. Generate backup data (Export)
    final backupData = await backupService.generateBackupData();

    // 3. Clear the database to simulate wiping data
    await db.delete(db.repairParts).go();
    await db.delete(db.repairs).go();
    await db.delete(db.payments).go();
    await db.delete(db.customers).go();
    await db.delete(db.inventory).go();
    await db.delete(db.settingsTable).go();

    // Verify DB is empty
    expect((await db.select(db.customers).get()).length, 0);
    expect((await db.select(db.repairs).get()).length, 0);

    // 4. Restore from backup data (Import)
    // The previous dynamic casting threw errors, this checks if it works
    await backupService.restoreFromData(backupData);

    // 5. Verify the data matches
    final customers = await db.select(db.customers).get();
    expect(customers.length, 1);
    expect(customers.first.name, 'Test Customer');

    final inventory = await db.select(db.inventory).get();
    expect(inventory.length, 1);
    expect(inventory.first.name, 'Test Part');

    final repairs = await db.select(db.repairs).get();
    expect(repairs.length, 1);
    expect(repairs.first.bikeModel, 'Yamaha');
    expect(repairs.first.totalCost, 60.0);

    final parts = await db.select(db.repairParts).get();
    expect(parts.length, 1);
    expect(parts.first.partName, 'Test Part');

    final payments = await db.select(db.payments).get();
    expect(payments.length, 1);
    expect(payments.first.amount, 20.0);
  });
}
