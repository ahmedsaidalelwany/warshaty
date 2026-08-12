import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:warshaty/core/database/tables/app_notifications.dart';
import 'package:warshaty/core/database/tables/customers.dart';
import 'package:warshaty/core/database/tables/inventory.dart';
import 'package:warshaty/core/database/tables/payments.dart';
import 'package:warshaty/core/database/tables/repair_parts.dart';
import 'package:warshaty/core/database/tables/repairs.dart';
import 'package:warshaty/core/database/tables/scheduled_payments.dart';
import 'package:warshaty/core/database/tables/settings_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Customers,
    Inventory,
    Repairs,
    RepairParts,
    Payments,
    SettingsTable,
    AppNotifications,
    ScheduledPayments,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.alterTable(
            TableMigration(
              inventory,
              columnTransformer: {
                inventory.barcode: const CustomExpression('NULL'),
              },
            ),
          );
        }
        if (from < 3) {
          await m.addColumn(repairs, repairs.dueDate);
        }
        if (from < 4) {
          await m.createIndex(idxRepairsCustomer);
          await m.createIndex(idxRepairsStatusCreated);
          await m.createIndex(idxRepairPartsRepair);
          await m.createIndex(idxRepairPartsPart);
          await m.createIndex(idxPaymentsCustomer);
          await m.createIndex(idxPaymentsDate);
        }
        if (from < 5) {
          await m.createTable(appNotifications);
        }
        if (from < 6) {
          await m.addColumn(repairs, repairs.operationType);
          await m.addColumn(repairs, repairs.oilType);
          await m.addColumn(repairs, repairs.oilQuantity);
          await m.addColumn(repairs, repairs.oilPrice);
          // Set default value for existing repairs
          await customStatement(
            "UPDATE repairs SET operation_type = 'maintenance' WHERE operation_type IS NULL;",
          );
        }
        if (from < 7) {
          await m.createTable(scheduledPayments);
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> deleteAllWorkshopData() {
    return transaction(() async {
      await delete(appNotifications).go();
      await delete(scheduledPayments).go();
      await delete(payments).go();
      await delete(repairParts).go();
      await delete(repairs).go();
      await delete(inventory).go();
      await delete(customers).go();
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'warshaty.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
