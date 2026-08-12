import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/notifications/domain/entities/notification_entity.dart';
import 'package:warshaty/features/notifications/domain/repositories/notification_repository.dart';
import 'package:warshaty/features/notifications/domain/usecases/notification_usecases.dart';

class MockNotificationRepository implements NotificationRepository {
  @override
  Future<Either<Failure, void>> clearAll() async => const Right(null);

  @override
  Future<Either<Failure, void>> createNotification({
    required String title,
    required String body,
    required String type,
    String? payload,
  }) async => const Right(null);

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() async =>
      const Right([]);

  @override
  Future<Either<Failure, int>> getUnreadCount() async => const Right(5);

  @override
  Future<Either<Failure, void>> markAsRead(int id) async => const Right(null);
}

void main() {
  late MockNotificationRepository repository;

  setUp(() {
    repository = MockNotificationRepository();
  });

  group('Notification UseCases', () {
    test('GetNotifications should return list', () async {
      final usecase = GetNotifications(repository);
      final result = await usecase();
      expect(result.isRight(), true);
    });

    test('GetUnreadCount should return unread count', () async {
      final usecase = GetUnreadCount(repository);
      final result = await usecase();
      expect(result, const Right(5));
    });

    test('MarkNotificationAsRead should execute', () async {
      final usecase = MarkNotificationAsRead(repository);
      final result = await usecase(1);
      expect(result.isRight(), true);
    });

    test('ClearAllNotifications should execute', () async {
      final usecase = ClearAllNotifications(repository);
      final result = await usecase();
      expect(result.isRight(), true);
    });

    test('CreateNotification should execute', () async {
      final usecase = CreateNotification(repository);
      final result = await usecase(title: 'T', body: 'B', type: 'type');
      expect(result.isRight(), true);
    });
  });
}
