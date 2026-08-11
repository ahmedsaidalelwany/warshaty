import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class GetInventoryItems implements StreamUseCase<List<InventoryItemEntity>, NoParams> {
  GetInventoryItems(this._repository);
  final InventoryRepository _repository;

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> call(NoParams params) => _repository.watchAll();
}

class SearchInventory implements UseCase<List<InventoryItemEntity>, String> {
  SearchInventory(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> call(String query) => _repository.search(query);
}

class AddInventoryItem implements UseCase<int, InventoryItemParams> {
  AddInventoryItem(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, int>> call(InventoryItemParams params) => _repository.add(params);
}

class UpdateInventoryItemParams {
  UpdateInventoryItemParams({required this.id, required this.params});
  final int id;
  final InventoryItemParams params;
}

class UpdateInventoryItem implements UseCase<bool, UpdateInventoryItemParams> {
  UpdateInventoryItem(this._repository, this._notificationService, this._storageService);
  final InventoryRepository _repository;
  final NotificationService _notificationService;
  final StorageService _storageService;

  @override
  Future<Either<Failure, bool>> call(UpdateInventoryItemParams params) async {
    final oldItemEither = await _repository.watchAll().first;
    InventoryItemEntity? oldItem;
    oldItemEither.fold(
      (f) {},
      (items) => oldItem = items.where((i) => i.id == params.id).firstOrNull,
    );

    final result = await _repository.update(params.id, params.params);

    return result.fold(
      (failure) async => Left(failure),
      (success) async {
        if (oldItem != null && _storageService.lowStockNotificationsEnabled) {
          final oldQuantity = oldItem!.quantity;
          final newQuantity = params.params.quantity;
          final minQuantity = params.params.minQuantity;

          if (oldQuantity > minQuantity && newQuantity <= minQuantity) {
            try {
              await _notificationService.showLowStockAlert(
                InventoryItemEntity(
                  id: params.id,
                  name: params.params.name,
                  quantity: newQuantity,
                  minQuantity: minQuantity,
                  purchasePrice: params.params.purchasePrice,
                  sellingPrice: params.params.sellingPrice,
                  createdAt: oldItem!.createdAt,
                  partNumber: params.params.partNumber,
                  barcode: params.params.barcode,
                  notes: params.params.notes,
                ),
                'Low Stock Alert',
                '${params.params.name} is running low on stock ($newQuantity remaining).',
              );
            } catch (_) {}
          }
        }
        return Right(success);
      }
    );
  }
}

class DeleteInventoryItem implements UseCase<void, int> {
  DeleteInventoryItem(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}
