import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class GetRepairs implements StreamUseCase<List<RepairEntity>, NoParams> {
  GetRepairs(this._repository);
  final RepairRepository _repository;
  
  @override
  Stream<Either<Failure, List<RepairEntity>>> call(NoParams params) => _repository.watchAll();
}

class GetRepairDetails implements StreamUseCase<RepairEntity?, int> {
  GetRepairDetails(this._repository);
  final RepairRepository _repository;
  
  @override
  Stream<Either<Failure, RepairEntity?>> call(int id) => _repository.watchById(id);
}

class AddRepair implements UseCase<int, RepairParams> {
  AddRepair(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, int>> call(RepairParams params) => _repository.add(params);
}

class UpdateRepairParams {
  const UpdateRepairParams(this.id, this.params);
  final int id;
  final RepairParams params;
}

class UpdateRepair implements UseCase<bool, UpdateRepairParams> {
  UpdateRepair(this._repository, this._notificationService, this._storageService);
  final RepairRepository _repository;
  final NotificationService _notificationService;
  final StorageService _storageService;
  
  @override
  Future<Either<Failure, bool>> call(UpdateRepairParams params) async {
    final result = await _repository.update(params.id, params.params);
    return result.fold(
      (failure) => Left(failure),
      (success) async {
        final repairEither = await _repository.getById(params.id);
        await repairEither.fold(
          (f) async {},
          (repair) async {
            if (repair != null) {
              try {
                await _notificationService.cancelDebtReminder(repair.id);
              } catch (_) {}
              if (repair.remainingAmount > 0 && repair.dueDate != null && _storageService.debtDueNotificationsEnabled) {
                try {
                  await _notificationService.scheduleDebtReminder(
                    repair,
                    'Debt Reminder',
                    'Unpaid balance of ${repair.remainingAmount} for ${repair.customer.name}',
                    repair.dueDate!,
                  );
                } catch (_) {}
              }
            }
          },
        );
        return Right(success);
      }
    );
  }
}

class DeleteRepair implements UseCase<void, int> {
  DeleteRepair(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}

class AddRepairPart implements UseCase<void, AddRepairPartParams> {
  AddRepairPart(
    this._repository,
    this._inventoryRepository,
    this._notificationService,
    this._storageService,
  );
  final RepairRepository _repository;
  final InventoryRepository _inventoryRepository;
  final NotificationService _notificationService;
  final StorageService _storageService;
  
  @override
  Future<Either<Failure, void>> call(AddRepairPartParams params) async {
    // Fetch item before deduction to know oldQuantity
    final oldItemEither = await _inventoryRepository.getById(params.partId);
    InventoryItemEntity? oldItem;
    oldItemEither.fold((l) => null, (item) => oldItem = item);

    final result = await _repository.addPart(params.repairId, params.partId, params.quantity, params.unitPrice);

    return result.fold(
      (failure) async => Left(failure),
      (success) async {
        if (oldItem != null && _storageService.lowStockNotificationsEnabled) {
          final oldQty = oldItem!.quantity;
          final newQty = oldQty - params.quantity;
          final minQty = oldItem!.minQuantity;

          if (oldQty > minQty && newQty <= minQty) {
            try {
              await _notificationService.showLowStockAlert(
                InventoryItemEntity(
                  id: oldItem!.id,
                  name: oldItem!.name,
                  quantity: newQty,
                  minQuantity: oldItem!.minQuantity,
                  purchasePrice: oldItem!.purchasePrice,
                  sellingPrice: oldItem!.sellingPrice,
                  createdAt: oldItem!.createdAt,
                  partNumber: oldItem!.partNumber,
                  barcode: oldItem!.barcode,
                  notes: oldItem!.notes,
                ),
                'Low Stock Alert',
                '${oldItem!.name} is running low on stock ($newQty remaining).',
              );
            } catch (_) {}
          }
        }
        return Right(success);
      },
    );
  }
}

class RemoveRepairPart implements UseCase<void, int> {
  RemoveRepairPart(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(int repairPartId) => _repository.removePart(repairPartId);
}

class AddRepairPaymentParams {
  const AddRepairPaymentParams(this.repairId, this.customerId, this.amount, this.notes);
  final int repairId;
  final int customerId;
  final double amount;
  final String? notes;
}

class AddRepairPayment implements UseCase<void, AddRepairPaymentParams> {
  AddRepairPayment(this._repository, this._notificationService);
  final RepairRepository _repository;
  final NotificationService _notificationService;
  
  @override
  Future<Either<Failure, void>> call(AddRepairPaymentParams params) async {
    final result = await _repository.addPayment(params.repairId, params.customerId, params.amount, params.notes);
    return result.fold(
      (failure) => Left(failure),
      (success) async {
        final repairEither = await _repository.getById(params.repairId);
        await repairEither.fold(
          (f) async {},
          (repair) async {
            if (repair != null && repair.remainingAmount <= 0) {
              try {
                await _notificationService.cancelDebtReminder(repair.id);
              } catch (_) {}
            }
          },
        );
        return Right(success);
      }
    );
  }
}

class CreateRepairWithDetailsParams {

  const CreateRepairWithDetailsParams({
    required this.repair,
    required this.parts,
    required this.initialPayment,
  });
  final RepairParams repair;
  final List<AddRepairPartParams> parts;
  final double initialPayment;
}

class CreateRepairWithDetails implements UseCase<int, CreateRepairWithDetailsParams> {
  CreateRepairWithDetails(
    this._repository,
    this._inventoryRepository,
    this._notificationService,
    this._storageService,
  );
  final RepairRepository _repository;
  final InventoryRepository _inventoryRepository;
  final NotificationService _notificationService;
  final StorageService _storageService;
  
  @override
  Future<Either<Failure, int>> call(CreateRepairWithDetailsParams params) async {
    // Fetch items before deduction to know oldQuantity
    final oldItems = <int, InventoryItemEntity>{};
    for (final p in params.parts) {
      final oldItemEither = await _inventoryRepository.getById(p.partId);
      oldItemEither.fold((l) => null, (item) {
        if (item != null) oldItems[p.partId] = item;
      });
    }

    final result = await _repository.createRepairWithDetails(params.repair, params.parts, params.initialPayment);
    return result.fold(
      (failure) async => Left(failure),
      (repairId) async {
        final repairEither = await _repository.getById(repairId);
        await repairEither.fold(
          (f) async {},
          (repair) async {
            if (repair != null && repair.remainingAmount > 0 && repair.dueDate != null && _storageService.debtDueNotificationsEnabled) {
              try {
                await _notificationService.scheduleDebtReminder(
                  repair,
                  'Debt Reminder',
                  'Unpaid balance of ${repair.remainingAmount} for ${repair.customer.name}',
                  repair.dueDate!,
                );
              } catch (_) {}
            }
          },
        );

        if (_storageService.lowStockNotificationsEnabled) {
          for (final p in params.parts) {
            final oldItem = oldItems[p.partId];
            if (oldItem != null) {
              final oldQty = oldItem.quantity;
              final newQty = oldQty - p.quantity;
              final minQty = oldItem.minQuantity;

              if (oldQty > minQty && newQty <= minQty) {
                try {
                  await _notificationService.showLowStockAlert(
                    InventoryItemEntity(
                      id: oldItem.id,
                      name: oldItem.name,
                      quantity: newQty,
                      minQuantity: oldItem.minQuantity,
                      purchasePrice: oldItem.purchasePrice,
                      sellingPrice: oldItem.sellingPrice,
                      createdAt: oldItem.createdAt,
                      partNumber: oldItem.partNumber,
                      barcode: oldItem.barcode,
                      notes: oldItem.notes,
                    ),
                    'Low Stock Alert',
                    '${oldItem.name} is running low on stock ($newQty remaining).',
                  );
                } catch (_) {}
              }
            }
          }
        }
        return Right(repairId);
      }
    );
  }
}

class GetRepairsByCustomer implements UseCase<List<RepairEntity>, int> {
  GetRepairsByCustomer(this._repository);
  final RepairRepository _repository;
  
  @override
  Future<Either<Failure, List<RepairEntity>>> call(int customerId) => _repository.getRepairsByCustomer(customerId);
}
