import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class CreateRepairWithDetails
    implements UseCase<int, CreateRepairWithDetailsParams> {
  CreateRepairWithDetails(
    this._repository,
    this._inventoryRepository,
    this._notificationPort,
    this._storageService,
  );
  final RepairRepository _repository;
  final InventoryRepository _inventoryRepository;
  final NotificationPort _notificationPort;
  final StorageService _storageService;

  @override
  Future<Either<Failure, int>> call(
    CreateRepairWithDetailsParams params,
  ) async {
    // Fetch items before deduction to know oldQuantity
    final oldItems = <int, InventoryItemEntity>{};
    for (final p in params.parts) {
      final oldItemEither = await _inventoryRepository.getById(p.partId);
      oldItemEither.fold((l) => null, (item) {
        if (item != null) oldItems[p.partId] = item;
      });
    }

    final result = await _repository.createRepairWithDetails(
      params.repair,
      params.parts,
      params.initialPayment,
    );
    return result.fold((failure) async => Left(failure), (repairId) async {
      final repairEither = await _repository.getById(repairId);
      await repairEither.fold((f) async {}, (repair) async {
        if (repair != null &&
            repair.remainingAmount > 0 &&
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
      });

      if (_storageService.lowStockNotificationsEnabled) {
        for (final p in params.parts) {
          final oldItem = oldItems[p.partId];
          if (oldItem != null) {
            final oldQty = oldItem.quantity;
            final newQty = oldQty - p.quantity;
            final minQty = oldItem.minQuantity;

            if (oldQty > minQty && newQty <= minQty) {
              try {
                await _notificationPort.showLowStockAlert(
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
    });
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
