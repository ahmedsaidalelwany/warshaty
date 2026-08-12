import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/repairs/data/datasources/repairs_local_data_source.dart';
import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';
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
    'Spare Part Sale operation saves correctly with default values',
    () async {
      final customerId = await db
          .into(db.customers)
          .insert(
            CustomersCompanion.insert(name: 'Test Customer', phone: '123456'),
          );

      final params = RepairParams(
        customerId: customerId,
        bikeModel: '-',
        problemDescription: '-',
        laborCost: 0.0,
        status: RepairStatus.pending,
        operationType: OperationType.sparePartSale,
      );
      final id = await repairsDataSource.add(params);
      final repair = await repairsDataSource.getById(id);

      expect(repair, isNotNull);
      expect(repair!.operationType, OperationType.sparePartSale);
      expect(repair.totalCost, 0.0);
      expect(repair.laborCost, 0.0);
    },
  );

  test('Oil Change operation calculates totalCost including oilCost', () async {
    final customerId = await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(name: 'Test Customer', phone: '123456'),
        );

    final params = RepairParams(
      customerId: customerId,
      bikeModel: '-',
      problemDescription: '-',
      laborCost: 50.0,
      status: RepairStatus.pending,
      operationType: OperationType.oilChange,
      oilType: '5W-30',
      oilQuantity: 2.0,
      oilPrice: 30.0,
    );

    final id = await repairsDataSource.add(params);
    final repair = await repairsDataSource.getById(id);

    expect(repair, isNotNull);
    expect(repair!.operationType, OperationType.oilChange);
    expect(repair.oilType, '5W-30');
    expect(repair.oilQuantity, 2.0);
    expect(repair.oilPrice, 30.0);
    expect(repair.totalCost, 110.0);
    expect(repair.remainingAmount, 110.0);
  });

  test('Maintenance operation uses parts and labor normally', () async {
    final customerId = await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(name: 'Test Customer', phone: '123456'),
        );

    final params = RepairParams(
      customerId: customerId,
      bikeModel: 'Yamaha',
      problemDescription: 'Brakes',
      laborCost: 100.0,
      status: RepairStatus.pending,
      operationType: OperationType.maintenance,
    );

    final id = await repairsDataSource.add(params);
    final repair = await repairsDataSource.getById(id);

    expect(repair, isNotNull);
    expect(repair!.operationType, OperationType.maintenance);
    expect(repair.totalCost, 100.0);
  });
}
