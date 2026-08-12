import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/notifications/domain/entities/notification_entity.dart';
import 'package:warshaty/features/notifications/domain/repositories/notification_repository.dart';

class GetNotifications {
  GetNotifications(this.repository);
  final NotificationRepository repository;
  Future<Either<Failure, List<NotificationEntity>>> call() =>
      repository.getNotifications();
}

class GetUnreadCount {
  GetUnreadCount(this.repository);
  final NotificationRepository repository;
  Future<Either<Failure, int>> call() => repository.getUnreadCount();
}

class MarkNotificationAsRead {
  MarkNotificationAsRead(this.repository);
  final NotificationRepository repository;
  Future<Either<Failure, void>> call(int id) => repository.markAsRead(id);
}

class ClearAllNotifications {
  ClearAllNotifications(this.repository);
  final NotificationRepository repository;
  Future<Either<Failure, void>> call() => repository.clearAll();
}

class CreateNotification {
  CreateNotification(this.repository);
  final NotificationRepository repository;
  Future<Either<Failure, void>> call({
    required String title,
    required String body,
    required String type,
    String? payload,
  }) {
    return repository.createNotification(
      title: title,
      body: body,
      type: type,
      payload: payload,
    );
  }
}
