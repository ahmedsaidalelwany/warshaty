import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class ConfirmScheduledPayment implements UseCase<void, int> {
  final DebtRepository repository;
  final NotificationPort notificationPort;

  ConfirmScheduledPayment(this.repository, this.notificationPort);

  @override
  Future<Either<Failure, void>> call(int id) async {
    // 1. Confirm it financially
    final result = await repository.confirmScheduledPayment(id);

    result.fold((l) => null, (_) async {
      try {
        await notificationPort.cancelPaymentReminders(id);
      } catch (e) {}
    });
    return result;
  }
}
