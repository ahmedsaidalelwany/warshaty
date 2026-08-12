import 'package:drift/drift.dart';
import 'package:warshaty/core/database/tables/customers.dart';
import 'package:warshaty/core/database/tables/repairs.dart';

@TableIndex(name: 'idx_scheduled_payments_customer', columns: {#customerId})
@TableIndex(name: 'idx_scheduled_payments_status', columns: {#status})
class ScheduledPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId =>
      integer().references(Customers, #id, onDelete: KeyAction.cascade)();
  IntColumn get repairId => integer().nullable().references(
    Repairs,
    #id,
    onDelete: KeyAction.cascade,
  )();
  RealColumn get amount => real()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get status => text().withDefault(
    const Constant('scheduled'),
  )(); // scheduled, paid, overdue, cancelled
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get paidAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}
