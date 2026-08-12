import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/usecases/confirm_scheduled_payment.dart';

class MockConfirmDebtRepository implements DebtRepository {
  @override
  Future<Either<Failure, void>> confirmScheduledPayment(
    int scheduledPaymentId,
  ) async {
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockConfirmNotificationPort implements NotificationPort {
  bool cancelled = false;
  bool shouldThrow = false;

  @override
  Future<void> cancelPaymentReminders(int scheduledPaymentId) async {
    if (shouldThrow) throw Exception('Cancel Failed');
    cancelled = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('ConfirmScheduledPayment UseCase', () {
    late MockConfirmDebtRepository repository;
    late MockConfirmNotificationPort notificationPort;
    late ConfirmScheduledPayment usecase;

    setUp(() {
      repository = MockConfirmDebtRepository();
      notificationPort = MockConfirmNotificationPort();
      usecase = ConfirmScheduledPayment(repository, notificationPort);
    });

    test('should confirm and cancel reminders', () async {
      final result = await usecase(1);

      expect(result.isRight(), true);
      expect(notificationPort.cancelled, true);
    });

    test('notification failure MUST NOT fail confirmation', () async {
      notificationPort.shouldThrow = true;
      final result = await usecase(1);

      expect(result.isRight(), true);
    });
  });
}
