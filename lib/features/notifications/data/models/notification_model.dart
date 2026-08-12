import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/notifications/domain/entities/notification_entity.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.title,
    required super.body,
    required super.type,
    required super.isRead,
    required super.createdAt,
    super.payload,
  });

  factory NotificationModel.fromDrift(AppNotification data) {
    return NotificationModel(
      id: data.id,
      title: data.title,
      body: data.body,
      type: data.type,
      payload: data.payload,
      isRead: data.isRead,
      createdAt: data.createdAt,
    );
  }
}
