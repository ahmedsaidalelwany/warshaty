import '../entities/inventory_item.dart';

/// Abstract repository interface for inventory operations.
abstract class InventoryRepository {
  /// Watches all inventory items.
  Stream<List<InventoryItemEntity>> watchAll();

  /// Watches a single inventory item by [id].
  Stream<InventoryItemEntity?> watchById(int id);

  /// Searches inventory by name or part number.
  Future<List<InventoryItemEntity>> search(String query);

  /// Retrieves a single item by [id].
  Future<InventoryItemEntity?> getById(int id);

  /// Adds a new inventory item.
  Future<int> add(InventoryItemParams params);

  /// Updates an existing inventory item.
  Future<bool> update(int id, InventoryItemParams params);

  /// Deducts stock from an item, ensuring it doesn't drop below 0.
  Future<bool> deductStock(int id, int amount);

  /// Deletes an inventory item.
  Future<void> delete(int id);
}
