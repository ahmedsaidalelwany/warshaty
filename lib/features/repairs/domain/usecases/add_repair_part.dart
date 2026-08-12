import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class AddRepairPart implements UseCase<void, AddRepairPartParams> {
  AddRepairPart(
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
  Future<Either<Failure, void>> call(AddRepairPartParams params) async {
    // Fetch item before deduction to know oldQuantity
    final oldItemEither = await _inventoryRepository.getById(params.partId);
    InventoryItemEntity? oldItem;
    oldItemEither.fold((l) => null, (item) => oldItem = item);

    final result = await _repository.addPart(
      params.repairId,
      params.partId,
      params.quantity,
      params.unitPrice,
    );

    return result.fold((failure) async => Left(failure), (success) async {
      if (oldItem != null && _storageService.lowStockNotificationsEnabled) {
        final oldQty = oldItem!.quantity;
        final newQty = oldQty - params.quantity;
        final minQty = oldItem!.minQuantity;

        if (oldQty > minQty && newQty <= minQty) {
          try {
            await _notificationPort.showLowStockAlert(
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
    });
  }
}
