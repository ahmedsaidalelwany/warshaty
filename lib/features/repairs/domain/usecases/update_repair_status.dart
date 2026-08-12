import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';
import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class UpdateRepairStatusParams {
  const UpdateRepairStatusParams(this.id, this.status);
  final int id;
  final RepairStatus status;
}

class UpdateRepairStatus implements UseCase<bool, UpdateRepairStatusParams> {
  UpdateRepairStatus(
    this._repository,
    this._notificationService,
    this._storageService,
  );

  final RepairRepository _repository;
  final NotificationService _notificationService;
  final StorageService _storageService;

  @override
  Future<Either<Failure, bool>> call(UpdateRepairStatusParams params) async {
    final repairEither = await _repository.getById(params.id);
    return repairEither.fold(Left.new, (repair) async {
      if (repair == null)
        return const Left(DatabaseFailure('Repair not found'));

      final currentStatus = repair.status;
      if (currentStatus == params.status) {
        return const Right(true);
      }

      final updateParams = RepairParams(
        operationType: OperationType.maintenance,
        customerId: repair.customer.id,
        bikeModel: repair.bikeModel,
        bikePlate: repair.bikePlate,
        problemDescription: repair.problemDescription,
        laborCost: repair.laborCost,
        status: params.status,
        createdAt: repair.createdAt,
        updatedAt: DateTime.now(),
        dueDate: repair.dueDate,
        notes: repair.notes,
      );

      final updateResult = await _repository.update(params.id, updateParams);

      return updateResult.fold((failure) async => Left(failure), (
        success,
      ) async {
        if (_storageService.repairStatusNotificationsEnabled) {
          if (currentStatus == RepairStatus.pending &&
              params.status == RepairStatus.completed) {
            try {
              await _notificationService.showRepairStatus(
                repair,
                'Repair Ready',
                'Repair for ${repair.bikeModel} is ready for pickup.',
              );
            } catch (_) {}
          }
        }
        return Right(success);
      });
    });
  }
}
