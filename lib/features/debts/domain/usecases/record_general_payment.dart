import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class RecordGeneralPayment
    implements UseCase<void, RecordGeneralPaymentParams> {
  RecordGeneralPayment(
    this._repository,
    this._repairRepository,
    this._notificationPort,
  );
  final DebtRepository _repository;
  final RepairRepository _repairRepository;
  final NotificationPort _notificationPort;

  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) async {
    // We need to identify affected repairs to cancel their reminders.
    // Let's fetch before, but we can't easily map the payment to exact repairs since the repo does it.
    // Instead, just fetch all customer's repairs after payment, and any that are <= 0, cancel them.
    final result = await _repository.recordGeneralPayment(
      params.customerId,
      params.amount,
      params.notes,
    );
    return result.fold(Left.new, (success) async {
      final repairsResult = await _repairRepository.getRepairsByCustomer(
        params.customerId,
      );
      await repairsResult.fold((f) async {}, (repairs) async {
        for (final repair in repairs) {
          if (repair.remainingAmount <= 0) {
            try {
              await _notificationPort.cancelDebtReminder(repair.id);
            } catch (_) {}
          }
        }
      });
      return Right(success);
    });
  }
}

class RecordGeneralPaymentParams {
  const RecordGeneralPaymentParams({
    required this.customerId,
    required this.amount,
    this.notes,
  });
  final int customerId;
  final double amount;
  final String? notes;
}
