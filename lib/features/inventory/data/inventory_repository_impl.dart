import 'package:drift/drift.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../domain/entities/inventory_item.dart';
import '../domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final AppDatabase _db;
  InventoryRepositoryImpl(this._db);

  InventoryItemEntity _toEntity(InventoryData row) {
    return InventoryItemEntity(
      id: row.id,
      name: row.name,
      partNumber: row.partNumber,
      quantity: row.quantity,
      minQuantity: row.minQuantity,
      purchasePrice: row.purchasePrice,
      sellingPrice: row.sellingPrice,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }

  @override
  Stream<List<InventoryItemEntity>> watchAll() {
    return (_db.select(_db.inventory)
          ..orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)]))
        .watch()
        .map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Stream<InventoryItemEntity?> watchById(int id) {
    return (_db.select(_db.inventory)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toEntity(row));
  }

  @override
  Future<List<InventoryItemEntity>> search(String query) async {
    if (query.trim().isEmpty) {
      final rows = await (_db.select(_db.inventory)..limit(AppConstants.searchQueryLimit)).get();
      return rows.map(_toEntity).toList();
    }
    final q = '%${query.trim()}%';
    final rows = await (_db.select(_db.inventory)
          ..where((t) => t.name.like(q) | t.partNumber.like(q))
          ..limit(AppConstants.searchQueryLimit))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<InventoryItemEntity?> getById(int id) async {
    final row = await (_db.select(_db.inventory)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<int> add(InventoryItemParams params) {
    return _db.into(_db.inventory).insert(InventoryCompanion(
      name: Value(params.name),
      partNumber: Value(params.partNumber),
      quantity: Value(params.quantity),
      minQuantity: Value(params.minQuantity),
      purchasePrice: Value(params.purchasePrice),
      sellingPrice: Value(params.sellingPrice),
      notes: Value(params.notes),
    ));
  }

  @override
  Future<bool> update(int id, InventoryItemParams params) async {
    final existing = await (_db.select(_db.inventory)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return false;
    return _db.update(_db.inventory).replace(existing.copyWith(
      name: params.name,
      partNumber: Value(params.partNumber),
      quantity: params.quantity,
      minQuantity: params.minQuantity,
      purchasePrice: params.purchasePrice,
      sellingPrice: params.sellingPrice,
      notes: Value(params.notes),
    ));
  }

  @override
  Future<bool> deductStock(int id, int amount) async {
    return _db.transaction(() async {
      final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (item == null || item.quantity < amount) return false;
      await _db.update(_db.inventory).replace(item.copyWith(
        quantity: item.quantity - amount,
      ));
      return true;
    });
  }

  @override
  Future<void> delete(int id) async {
    // Note: Do not cascade delete repair parts here. If an item is deleted from inventory,
    // existing historical repairs that used this part should still show it as a line item.
    // The relationship is soft (partId is nullable in RepairParts).
    // Let's just null out the partId in RepairParts so history is kept.
    await _db.transaction(() async {
      await (_db.update(_db.repairParts)..where((t) => t.partId.equals(id)))
          .write(const RepairPartsCompanion(partId: Value(null)));
      await (_db.delete(_db.inventory)..where((t) => t.id.equals(id))).go();
    });
  }
}
