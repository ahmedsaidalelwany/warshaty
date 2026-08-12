import 'package:drift/drift.dart';
import 'package:warshaty/core/database/tables/customers.dart';

@TableIndex(name: 'idx_payments_customer', columns: {#customerId})
@TableIndex(name: 'idx_payments_date', columns: {#paymentDate})
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId =>
      integer().references(Customers, #id, onDelete: KeyAction.cascade)();
  IntColumn get repairId => integer().nullable()();
  RealColumn get amount => real()();
  DateTimeColumn get paymentDate =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get notes => text().nullable()();
}
