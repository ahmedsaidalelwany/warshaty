import 'package:drift/drift.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/notifications/data/models/notification_model.dart';

abstract class NotificationsLocalDataSource {
  Future<List<NotificationModel>> getNotifications();
  Future<int> getUnreadCount();
  Future<void> markAsRead(int id);
  Future<void> clearAll();
  Future<void> insertNotification(AppNotificationsCompanion companion);
}

class NotificationsLocalDataSourceImpl implements NotificationsLocalDataSource {
  NotificationsLocalDataSourceImpl(this.database);
  final AppDatabase database;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final query = database.select(database.appNotifications)
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);
    final results = await query.get();
    return results.map(NotificationModel.fromDrift).toList();
  }

  @override
  Future<int> getUnreadCount() async {
    final query = database.select(database.appNotifications)
      ..where((t) => t.isRead.equals(false));
    final results = await query.get();
    return results.length;
  }

  @override
  Future<void> markAsRead(int id) async {
    await (database.update(database.appNotifications)
          ..where((t) => t.id.equals(id)))
        .write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  @override
  Future<void> clearAll() async {
    await database.delete(database.appNotifications).go();
  }

  @override
  Future<void> insertNotification(AppNotificationsCompanion companion) async {
    await database.into(database.appNotifications).insert(companion);
  }
}
