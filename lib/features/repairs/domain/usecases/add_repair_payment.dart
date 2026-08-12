import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class AddRepairPayment implements UseCase<void, AddRepairPaymentParams> {
  AddRepairPayment(this._repository, this._notificationPort);
  final RepairRepository _repository;
  final NotificationPort _notificationPort;

  @override
  Future<Either<Failure, void>> call(AddRepairPaymentParams params) async {
    final result = await _repository.addPayment(
      params.repairId,
      params.customerId,
      params.amount,
      params.notes,
    );
    return result.fold(Left.new, (success) async {
      final repairEither = await _repository.getById(params.repairId);
      await repairEither.fold((f) async {}, (repair) async {
        if (repair != null && repair.remainingAmount <= 0) {
          try {
            await _notificationPort.cancelDebtReminder(repair.id);
          } catch (_) {}
        }
      });
      return Right(success);
    });
  }
}

class AddRepairPaymentParams {
  const AddRepairPaymentParams(
    this.repairId,
    this.customerId,
    this.amount,
    this.notes,
  );
  final int repairId;
  final int customerId;
  final double amount;
  final String? notes;
}
