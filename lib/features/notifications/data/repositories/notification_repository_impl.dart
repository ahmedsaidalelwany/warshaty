import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:warshaty/features/notifications/domain/entities/notification_entity.dart';
import 'package:warshaty/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this.localDataSource);
  final NotificationsLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() async {
    try {
      final models = await localDataSource.getNotifications();
      return Right(models);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      final count = await localDataSource.getUnreadCount();
      return Right(count);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(int id) async {
    try {
      await localDataSource.markAsRead(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearAll() async {
    try {
      await localDataSource.clearAll();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createNotification({
    required String title,
    required String body,
    required String type,
    String? payload,
  }) async {
    try {
      final companion = AppNotificationsCompanion.insert(
        title: title,
        body: body,
        type: type,
        payload: payload != null ? Value(payload) : const Value.absent(),
        createdAt: Value(DateTime.now()),
      );
      await localDataSource.insertNotification(companion);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
