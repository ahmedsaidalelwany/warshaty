import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/ports/widget_snapshot_port.dart';
import 'package:warshaty/core/services/widget_snapshot_model.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/data/datasources/customers_local_data_source.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/debts/data/datasources/debts_local_data_source.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/data/datasources/repairs_local_data_source.dart';
import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:warshaty/features/settings/domain/usecases/delete_all_workshop_data.dart';

class FakeWidgetSnapshotPort implements WidgetSnapshotPort {
  WorkshopWidgetSnapshot? savedSnapshot;
  bool shouldThrowOnUpdate = false;
  int updateCallCount = 0;

  @override
  Future<void> saveSnapshot(WorkshopWidgetSnapshot snapshot) async {
    savedSnapshot = snapshot;
  }

  @override
  Future<WorkshopWidgetSnapshot?> getSnapshot() async {
    return savedSnapshot;
  }

  @override
  Future<void> updateWidget() async {
    updateCallCount++;
    if (shouldThrowOnUpdate) {
      throw Exception('Fake Widget Update Failure');
    }
  }
}

class FakeNotificationPort implements NotificationPort {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;
  late FakeWidgetSnapshotPort fakeSnapshotPort;
  late WidgetSyncService syncService;
  late CustomersLocalDataSourceImpl customersDS;
  late RepairsLocalDataSourceImpl repairsDS;
  late InventoryLocalDataSourceImpl inventoryDS;
  late DebtsLocalDataSourceImpl debtsDS;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fakeSnapshotPort = FakeWidgetSnapshotPort();
    syncService = WidgetSyncService(db, fakeSnapshotPort);
    inventoryDS = InventoryLocalDataSourceImpl(db, syncService);
    customersDS = CustomersLocalDataSourceImpl(db, syncService);
    repairsDS = RepairsLocalDataSourceImpl(db, inventoryDS, syncService);
    debtsDS = DebtsLocalDataSourceImpl(db, syncService);
  });

  tearDown(() async {
    await db.close();
  });

  group('WorkshopWidgetSnapshot Serialization & Fallbacks', () {
    test('1. Empty snapshot default values', () {
      final empty = WorkshopWidgetSnapshot.empty(locale: 'en');
      expect(empty.totalDebt, 0.0);
      expect(empty.todayRevenue, 0.0);
      expect(empty.customerCount, 0);
      expect(empty.activeOperations, 0);
      expect(empty.overduePaymentsCount, 0);
      expect(empty.lowStockCount, 0);
      expect(empty.nextPaymentAmount, 0.0);
      expect(empty.nextPaymentDate, null);
      expect(empty.locale, 'en');
    });

    test('2. Serialization to Map and JSON', () {
      final snapshot = WorkshopWidgetSnapshot(
        totalDebt: 1500.50,
        todayRevenue: 500.0,
        customerCount: 12,
        activeOperations: 4,
        overduePaymentsCount: 2,
        lowStockCount: 3,
        nextPaymentAmount: 250.0,
        nextPaymentDate: DateTime(2026, 8, 20),
        lastUpdated: DateTime(2026, 8, 12, 12, 0),
        locale: 'ar',
      );

      final jsonStr = snapshot.toJson();
      final restored = WorkshopWidgetSnapshot.fromJson(jsonStr);

      expect(restored.totalDebt, 1500.50);
      expect(restored.todayRevenue, 500.0);
      expect(restored.customerCount, 12);
      expect(restored.activeOperations, 4);
      expect(restored.overduePaymentsCount, 2);
      expect(restored.lowStockCount, 3);
      expect(restored.nextPaymentAmount, 250.0);
      expect(restored.nextPaymentDate, DateTime(2026, 8, 20));
      expect(restored.locale, 'ar');
    });

    test('3. Corrupted snapshot fallback to safe empty state', () {
      final corrupted = WorkshopWidgetSnapshot.fromJson('{invalid_json:true]');
      expect(corrupted.totalDebt, 0.0);
      expect(corrupted.customerCount, 0);
      expect(corrupted.locale, 'ar');
    });
  });

  group('Widget Snapshot Synchronization & Data Integrity', () {
    test('4. Customer creation updates widget customerCount', () async {
      await customersDS.add(
        const CustomerParams(name: 'Ahmed Widget', phone: '01000000000'),
      );

      final snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot, isNotNull);
      expect(snapshot!.customerCount, 1);
    });

    test('5. Financial lifecycle updates totalDebt and todayRevenue', () async {
      final cId = await customersDS.add(
        const CustomerParams(name: 'Financial Client', phone: '01111111111'),
      );

      await repairsDS.add(
        RepairParams(
          customerId: cId,
          bikeModel: 'Yamaha YZF',
          bikePlate: '123 ABC',
          problemDescription: 'Brake service',
          laborCost: 1000.0,
          operationType: OperationType.maintenance,
          status: RepairStatus.inProgress,
        ),
      );

      var snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot!.totalDebt, 1000.0);
      expect(snapshot.todayRevenue, 0.0);
      expect(snapshot.activeOperations, 1);

      await debtsDS.recordGeneralPayment(cId, 400.0, 'Partial cash payment');

      snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot!.totalDebt, 600.0);
      expect(snapshot.todayRevenue, 400.0);
    });

    test('6. Scheduled & overdue payments update snapshot metrics', () async {
      final cId = await customersDS.add(
        const CustomerParams(name: 'Schedule Client', phone: '01222222222'),
      );

      // Overdue scheduled payment
      await debtsDS.schedulePayment(
        cId,
        null,
        300.0,
        DateTime.now().subtract(const Duration(days: 2)),
        'Overdue note',
      );

      // Upcoming scheduled payment
      await debtsDS.schedulePayment(
        cId,
        null,
        500.0,
        DateTime.now().add(const Duration(days: 5)),
        'Future note',
      );

      var snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot!.overduePaymentsCount, 1);
      expect(snapshot.nextPaymentAmount, 500.0);

      // Confirm the overdue scheduled payment
      final scheduledList = await db.select(db.scheduledPayments).get();
      final overduePayment = scheduledList.firstWhere(
        (s) => s.amount == 300.0,
      );

      await debtsDS.confirmScheduledPayment(overduePayment.id);

      snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot!.overduePaymentsCount, 0);
      expect(snapshot.todayRevenue, 300.0);
    });

    test('7. Low stock items count updates snapshot', () async {
      await inventoryDS.add(
        const InventoryItemParams(
          name: 'Engine Oil',
          partNumber: 'OIL-001',
          quantity: 2,
          minQuantity: 5,
          purchasePrice: 100.0,
          sellingPrice: 150.0,
        ),
      );

      final snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot!.lowStockCount, 1);
    });

    test(
      '8. Customer deletion purges customer data and refreshes snapshot',
      () async {
        final cId = await customersDS.add(
          const CustomerParams(name: 'Delete Target', phone: '01555555555'),
        );

        await repairsDS.add(
          RepairParams(
            customerId: cId,
            bikeModel: 'Honda CBR',
            bikePlate: '999 XYZ',
            problemDescription: 'Engine tuneup',
            laborCost: 800.0,
            operationType: OperationType.maintenance,
            status: RepairStatus.inProgress,
          ),
        );

        expect(fakeSnapshotPort.savedSnapshot!.customerCount, 1);
        expect(fakeSnapshotPort.savedSnapshot!.totalDebt, 800.0);

        await customersDS.delete(cId);

        final snapshot = fakeSnapshotPort.savedSnapshot;
        expect(snapshot!.customerCount, 0);
        expect(snapshot.totalDebt, 0.0);
        expect(snapshot.activeOperations, 0);
      },
    );

    test('9. Delete All Workshop Data resets snapshot to 0 defaults', () async {
      final cId = await customersDS.add(
        const CustomerParams(name: 'Workshop Owner', phone: '01010101010'),
      );

      await repairsDS.add(
        RepairParams(
          customerId: cId,
          bikeModel: 'Suzuki',
          bikePlate: '555 ABC',
          problemDescription: 'Tire replacement',
          laborCost: 300.0,
          operationType: OperationType.maintenance,
          status: RepairStatus.inProgress,
        ),
      );

      final settingsRepo = SettingsRepositoryImpl(db);
      final deleteAll = DeleteAllWorkshopData(
        settingsRepo,
        FakeNotificationPort(),
        syncService,
      );

      await deleteAll(NoParams());

      final snapshot = fakeSnapshotPort.savedSnapshot;
      expect(snapshot!.totalDebt, 0.0);
      expect(snapshot.todayRevenue, 0.0);
      expect(snapshot.customerCount, 0);
      expect(snapshot.activeOperations, 0);
      expect(snapshot.lowStockCount, 0);
    });

    test(
      '10. Safety Isolation: Widget refresh failure does NOT rollback DB transaction',
      () async {
        fakeSnapshotPort.shouldThrowOnUpdate = true;

        final cId = await customersDS.add(
          const CustomerParams(
            name: 'Resilient Customer',
            phone: '01999999999',
          ),
        );

        expect(cId, isPositive);
        final cInDb = await customersDS.getById(cId);
        expect(cInDb, isNotNull);
        expect(cInDb!.name, 'Resilient Customer');
      },
    );
  });
}
