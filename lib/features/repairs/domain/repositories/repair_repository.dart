import '../entities/repair_entity.dart';

abstract class RepairRepository {
  /// Watches all repairs, including their associated customer, parts, and payments.
  Stream<List<RepairEntity>> watchAll();

  /// Watches a single repair by [id].
  Stream<RepairEntity?> watchById(int id);

  /// Retrieves a single repair by [id].
  Future<RepairEntity?> getById(int id);

  /// Creates a new repair work order. Returns the generated ID.
  Future<int> add(RepairParams params);

  /// Updates an existing repair.
  Future<bool> update(int id, RepairParams params);

  /// Adds a part to a repair and deducts it from inventory stock.
  Future<void> addPart(int repairId, int partId, int quantity, double unitPrice);

  /// Removes a part from a repair and restores it to inventory stock.
  Future<void> removePart(int repairPartId);

  /// Adds a payment to a repair.
  Future<void> addPayment(int repairId, int customerId, double amount, String? notes);

  /// Deletes a repair and cleans up associated parts/payments (restoring inventory).
  Future<void> delete(int id);
}
