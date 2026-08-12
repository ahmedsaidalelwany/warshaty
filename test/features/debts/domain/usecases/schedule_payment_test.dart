import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/usecases/schedule_payment.dart';

class MockDebtRepository implements DebtRepository {
  @override
  Future<Either<Failure, void>> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  ) async {
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockNotificationPort implements NotificationPort {
  bool didCallReconcile = false;
  bool shouldThrow = false;

  @override
  Future<void> reconcileNotifications() async {
    if (shouldThrow) throw Exception('Notification Failed');
    didCallReconcile = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SchedulePayment UseCase', () {
    late MockDebtRepository repository;
    late MockNotificationPort notificationPort;
    late SchedulePayment usecase;

    setUp(() {
      repository = MockDebtRepository();
      notificationPort = MockNotificationPort();
      usecase = SchedulePayment(repository, notificationPort);
    });

    final tParams = SchedulePaymentParams(
      customerId: 1,
      amount: 100,
      dueDate: DateTime.now().add(const Duration(days: 7)),
    );

    test('should return success and call reconcile on success', () async {
      final result = await usecase(tParams);

      expect(result.isRight(), true);
      expect(notificationPort.didCallReconcile, true);
    });

    test('notification failure MUST NOT fail financial transaction', () async {
      notificationPort.shouldThrow = true;
      final result = await usecase(tParams);

      expect(result.isRight(), true);
    });
  });
}
