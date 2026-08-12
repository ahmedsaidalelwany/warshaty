import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';

class SchedulePaymentParams {
  final int customerId;
  final int? repairId;
  final double amount;
  final DateTime dueDate;
  final String? notes;

  const SchedulePaymentParams({
    required this.customerId,
    this.repairId,
    required this.amount,
    required this.dueDate,
    this.notes,
  });
}

class SchedulePayment implements UseCase<void, SchedulePaymentParams> {
  final DebtRepository repository;
  final NotificationPort notificationPort;

  SchedulePayment(this.repository, this.notificationPort);

  @override
  Future<Either<Failure, void>> call(SchedulePaymentParams params) async {
    final result = await repository.schedulePayment(
      params.customerId,
      params.repairId,
      params.amount,
      params.dueDate,
      params.notes,
    );

    result.fold((l) => null, (_) async {
      try {
        await notificationPort.reconcileNotifications();
      } catch (e) {}
    });
    return result;
  }
}
