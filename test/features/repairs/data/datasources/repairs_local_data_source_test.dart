import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/repairs/data/datasources/repairs_local_data_source.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';

void main() {
  late AppDatabase db;
  late InventoryLocalDataSourceImpl inventoryDataSource;
  late RepairsLocalDataSourceImpl repairsDataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    inventoryDataSource = InventoryLocalDataSourceImpl(db);
    repairsDataSource = RepairsLocalDataSourceImpl(db, inventoryDataSource);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'createRepairWithDetails rolls back entirely if a part lacks stock mid-transaction',
    () async {
      // 1. Seed customer
      final customerId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion(
              name: const Value('Test Customer'),
              phone: const Value('123456789'),
              createdAt: Value(DateTime.now()),
            ),
          );

      // 2. Seed inventory parts (Part 1 has stock, Part 2 does not have enough)
      final part1Id = await db
          .into(db.inventory)
          .insert(
            InventoryCompanion(
              name: const Value('Part 1'),
              quantity: const Value(5),
              minQuantity: const Value(1),
              purchasePrice: const Value(10),
              sellingPrice: const Value(15),
              createdAt: Value(DateTime.now()),
            ),
          );

      final part2Id = await db
          .into(db.inventory)
          .insert(
            InventoryCompanion(
              name: const Value('Part 2'),
              quantity: const Value(1), // Only 1 in stock
              minQuantity: const Value(1),
              purchasePrice: const Value(20),
              sellingPrice: const Value(25),
              createdAt: Value(DateTime.now()),
            ),
          );

      final repairParams = RepairParams(
        customerId: customerId,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix engine',
        laborCost: 100,
        status: RepairStatus.pending,
      );

      final partsToUse = [
        AddRepairPartParams(
          repairId: 0,
          partId: part1Id,
          quantity: 2,
          unitPrice: 15,
        ),
        // Trying to use 3 of Part 2, but we only have 1 in stock!
        AddRepairPartParams(
          repairId: 0,
          partId: part2Id,
          quantity: 3,
          unitPrice: 25,
        ),
      ];

      // 3. Execute the transaction
      var caughtException = false;
      try {
        await repairsDataSource.createRepairWithDetails(
          repairParams,
          partsToUse,
          0,
        );
      } catch (e) {
        caughtException = true;
      }

      // 4. Verify exception was caught
      expect(caughtException, isTrue);

      // 5. Verify the ENTIRE transaction rolled back!
      // The repair should NOT exist.
      final repairsCount = await db.select(db.repairs).get();
      expect(repairsCount.length, equals(0));

      // Part 1 stock should NOT be deducted (still 5), because part 2 failed and rolled back the whole zone.
      final part1After = await (db.select(
        db.inventory,
      )..where((t) => t.id.equals(part1Id))).getSingle();
      expect(part1After.quantity, equals(5));

      // RepairParts should be empty
      final repairPartsCount = await db.select(db.repairParts).get();
      expect(repairPartsCount.length, equals(0));
    },
  );

  test(
    'createRepairWithDetails happy path: creates repair, deducts stock, adds parts, and commits',
    () async {
      // 1. Seed customer
      final customerId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion(
              name: const Value('Happy Customer'),
              phone: const Value('987654321'),
              createdAt: Value(DateTime.now()),
            ),
          );

      // 2. Seed inventory parts
      final part1Id = await db
          .into(db.inventory)
          .insert(
            InventoryCompanion(
              name: const Value('Happy Part 1'),
              quantity: const Value(10),
              minQuantity: const Value(2),
              purchasePrice: const Value(10),
              sellingPrice: const Value(20),
              createdAt: Value(DateTime.now()),
            ),
          );

      final repairParams = RepairParams(
        customerId: customerId,
        bikeModel: 'Honda',
        problemDescription: 'Oil change',
        laborCost: 50,
        status: RepairStatus.inProgress,
      );

      final partsToUse = [
        AddRepairPartParams(
          repairId: 0,
          partId: part1Id,
          quantity: 2,
          unitPrice: 20,
        ), // cost = 40.0
      ];

      // 3. Execute
      final repairId = await repairsDataSource.createRepairWithDetails(
        repairParams,
        partsToUse,
        10,
      );

      // 4. Verify
      final repair = await repairsDataSource.getById(repairId);
      expect(repair != null, isTrue);
      expect(repair!.totalCost, equals(90.0)); // 50 labor + 40 parts
      expect(repair.paidAmount, equals(10.0)); // 10 initial payment
      expect(repair.remainingAmount, equals(80.0)); // 90 - 10

      // Stock deducted
      final part1After = await (db.select(
        db.inventory,
      )..where((t) => t.id.equals(part1Id))).getSingle();
      expect(part1After.quantity, equals(8)); // 10 - 2

      // RepairParts added
      final repairParts = await (db.select(
        db.repairParts,
      )..where((t) => t.repairId.equals(repairId))).get();
      expect(repairParts.length, equals(1));
      expect(repairParts.first.partId, equals(part1Id));
      expect(repairParts.first.quantity, equals(2));
    },
  );
}
