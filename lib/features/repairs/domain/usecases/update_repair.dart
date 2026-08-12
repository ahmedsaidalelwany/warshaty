import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class UpdateRepair implements UseCase<bool, UpdateRepairParams> {
  UpdateRepair(this._repository, this._notificationPort, this._storageService);
  final RepairRepository _repository;
  final NotificationPort _notificationPort;
  final StorageService _storageService;

  @override
  Future<Either<Failure, bool>> call(UpdateRepairParams params) async {
    final result = await _repository.update(params.id, params.params);
    return result.fold(Left.new, (success) async {
      final repairEither = await _repository.getById(params.id);
      await repairEither.fold((f) async {}, (repair) async {
        if (repair != null) {
          try {
            await _notificationPort.cancelDebtReminder(repair.id);
          } catch (_) {}
          if (repair.remainingAmount > 0 &&
              repair.dueDate != null &&
              _storageService.debtDueNotificationsEnabled) {
            try {
              await _notificationPort.scheduleDebtReminder(
                repair,
                'Debt Reminder',
                'Unpaid balance of ${repair.remainingAmount} for ${repair.customer.name}',
                repair.dueDate!,
              );
            } catch (_) {}
          }
        }
      });
      return Right(success);
    });
  }
}

class UpdateRepairParams {
  const UpdateRepairParams(this.id, this.params);
  final int id;
  final RepairParams params;
}
