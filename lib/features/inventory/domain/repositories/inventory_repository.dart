import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

/// Abstract repository interface for inventory operations.
abstract class InventoryRepository {
  /// Watches all inventory items.
  Stream<Either<Failure, List<InventoryItemEntity>>> watchAll();

  /// Watches a single inventory item by [id].
  Stream<Either<Failure, InventoryItemEntity?>> watchById(int id);

  /// Searches inventory by name or part number.
  Future<Either<Failure, List<InventoryItemEntity>>> search(String query);

  /// Retrieves a single item by [id].
  Future<Either<Failure, InventoryItemEntity?>> getById(int id);

  /// Retrieves a single item by [barcode].
  Future<Either<Failure, InventoryItemEntity?>> getByBarcode(String barcode);

  /// Adds a new inventory item.
  Future<Either<Failure, int>> add(InventoryItemParams params);

  /// Updates an existing inventory item.
  Future<Either<Failure, bool>> update(int id, InventoryItemParams params);

  /// Deducts stock from an item, ensuring it doesn't drop below 0.
  Future<Either<Failure, bool>> deductStock(int id, int amount);

  /// Deletes an inventory item.
  Future<Either<Failure, void>> delete(int id);
}
