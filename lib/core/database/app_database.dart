import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// Tables

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get phone => text().withLength(min: 1, max: 30)();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Inventory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 150)();
  TextColumn get partNumber => text().nullable()();
  TextColumn get barcode => text().nullable().unique()();
  IntColumn get quantity => integer().withDefault(const Constant(0))();
  IntColumn get minQuantity => integer().withDefault(const Constant(2))();
  RealColumn get purchasePrice => real().withDefault(const Constant(0))();
  RealColumn get sellingPrice => real().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'idx_repairs_customer', columns: {#customerId})
@TableIndex(name: 'idx_repairs_status_created', columns: {#status, #createdAt})
class Repairs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id, onDelete: KeyAction.cascade)();
  TextColumn get bikeModel => text()();
  TextColumn get bikePlate => text().nullable()();
  TextColumn get problemDescription => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending, in_progress, completed, delivered
  RealColumn get laborCost => real().withDefault(const Constant(0))();
  RealColumn get partsCost => real().withDefault(const Constant(0))();
  RealColumn get totalCost => real().withDefault(const Constant(0))();
  RealColumn get paidAmount => real().withDefault(const Constant(0))();
  RealColumn get remainingAmount => real().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
}

@TableIndex(name: 'idx_repair_parts_repair', columns: {#repairId})
@TableIndex(name: 'idx_repair_parts_part', columns: {#partId})
class RepairParts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get repairId => integer().references(Repairs, #id, onDelete: KeyAction.cascade)();
  IntColumn get partId => integer().nullable()();
  TextColumn get partName => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  RealColumn get unitPrice => real().withDefault(const Constant(0))();
  RealColumn get totalPrice => real().withDefault(const Constant(0))();
}

@TableIndex(name: 'idx_payments_customer', columns: {#customerId})
@TableIndex(name: 'idx_payments_date', columns: {#paymentDate})
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id, onDelete: KeyAction.cascade)();
  IntColumn get repairId => integer().nullable()();
  RealColumn get amount => real()();
  DateTimeColumn get paymentDate => dateTime().withDefault(currentDateAndTime)();
  TextColumn get notes => text().nullable()();
}

class SettingsTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Customers, Inventory, Repairs, RepairParts, Payments, SettingsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.alterTable(TableMigration(
            inventory,
            columnTransformer: {
              inventory.barcode: const CustomExpression('NULL'),
            },
          ));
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
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'warshaty.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
