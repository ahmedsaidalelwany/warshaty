import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/app_database.dart';
import '../core/di/injection_container.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return sl<AppDatabase>();
});

final legacyInventoryRepositoryProvider = Provider<LegacyInventoryRepository>((ref) {
  return LegacyInventoryRepository(ref.watch(appDatabaseProvider));
});

final inventoryStreamProvider = StreamProvider<List<InventoryData>>((ref) {
  return ref.watch(legacyInventoryRepositoryProvider).watchInventory();
});

final lowStockStreamProvider = StreamProvider<List<InventoryData>>((ref) {
  return ref.watch(legacyInventoryRepositoryProvider).watchLowStock();
});

class LegacyInventoryRepository {
  final AppDatabase _db;

  LegacyInventoryRepository(this._db);

  Stream<List<InventoryData>> watchInventory() {
    return (_db.select(_db.inventory)
          ..orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)]))
        .watch();
  }

  Stream<List<InventoryData>> watchLowStock() {
    return (_db.select(_db.inventory)
          ..where((t) => t.quantity.isSmallerOrEqual(t.minQuantity)))
        .watch();
  }

  Future<List<InventoryData>> searchInventory(String query) {
    if (query.trim().isEmpty) {
      return (_db.select(_db.inventory)..limit(50)).get();
    }
    final q = '%${query.trim()}%';
    return (_db.select(_db.inventory)
          ..where((t) => t.name.like(q) | t.partNumber.like(q))
          ..limit(50))
        .get();
  }

  Future<int> addPart(InventoryCompanion part) {
    return _db.into(_db.inventory).insert(part);
  }

  Future<bool> updatePart(InventoryData part) {
    return _db.update(_db.inventory).replace(part);
  }

  Future<int> deletePart(int id) {
    return (_db.delete(_db.inventory)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateStock(int partId, int quantityDelta) async {
    final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(partId))).getSingleOrNull();
    if (item != null) {
      final newQty = (item.quantity + quantityDelta).clamp(0, 99999);
      await _db.update(_db.inventory).replace(item.copyWith(quantity: newQty));
    }
  }
}
