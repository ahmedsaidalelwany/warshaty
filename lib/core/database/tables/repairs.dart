import 'package:drift/drift.dart';
import 'package:warshaty/core/database/tables/customers.dart';

@TableIndex(name: 'idx_repairs_customer', columns: {#customerId})
@TableIndex(name: 'idx_repairs_status_created', columns: {#status, #createdAt})
class Repairs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId =>
      integer().references(Customers, #id, onDelete: KeyAction.cascade)();
  TextColumn get bikeModel => text()();
  TextColumn get bikePlate => text().nullable()();
  TextColumn get problemDescription => text()();
  TextColumn get status => text().withDefault(
    const Constant('pending'),
  )(); // pending, in_progress, completed, delivered
  RealColumn get laborCost => real().withDefault(const Constant(0))();
  RealColumn get partsCost => real().withDefault(const Constant(0))();
  RealColumn get totalCost => real().withDefault(const Constant(0))();
  RealColumn get paidAmount => real().withDefault(const Constant(0))();
  RealColumn get remainingAmount => real().withDefault(const Constant(0))();
  TextColumn get operationType => text().nullable()();
  TextColumn get oilType => text().nullable()();
  RealColumn get oilQuantity => real().nullable()();
  RealColumn get oilPrice => real().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
}
