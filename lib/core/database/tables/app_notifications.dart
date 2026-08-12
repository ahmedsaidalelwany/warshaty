import 'package:drift/drift.dart';

@DataClassName('AppNotification')
class AppNotifications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get type => text()(); // 'repair', 'debt', 'stock', 'general'
  TextColumn get payload => text().nullable()(); // JSON or ID for routing
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
