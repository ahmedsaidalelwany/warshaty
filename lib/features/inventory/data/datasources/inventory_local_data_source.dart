import 'dart:async';

import 'package:drift/drift.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/features/inventory/data/models/inventory_item_model.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

abstract class InventoryLocalDataSource {
  Stream<List<InventoryItemModel>> watchAll();
  Stream<InventoryItemModel?> watchById(int id);
  Future<List<InventoryItemModel>> search(String query);
  Future<InventoryItemModel?> getById(int id);
  Future<InventoryItemModel?> getByBarcode(String barcode);
  Future<int> add(InventoryItemParams params);
  Future<bool> updateItem(int id, InventoryItemParams params);
  Future<bool> deductStock(int id, int amount);
  Future<void> deleteItem(int id);
}

class InventoryLocalDataSourceImpl implements InventoryLocalDataSource {
  InventoryLocalDataSourceImpl(this._db, [this._widgetSyncService]);
  final AppDatabase _db;
  final WidgetSyncService? _widgetSyncService;

  @override
  Stream<List<InventoryItemModel>> watchAll() {
    return (_db.select(_db.inventory)
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch()
        .map((rows) => rows.map(InventoryItemModel.fromDb).toList());
  }

  @override
  Stream<InventoryItemModel?> watchById(int id) {
    return (_db.select(_db.inventory)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : InventoryItemModel.fromDb(row));
  }

  @override
  Future<List<InventoryItemModel>> search(String query) async {
    if (query.trim().isEmpty) {
      final rows = await (_db.select(
        _db.inventory,
      )..limit(AppConstants.searchQueryLimit)).get();
      return rows.map(InventoryItemModel.fromDb).toList();
    }
    final q = '%${query.trim()}%';
    final rows =
        await (_db.select(_db.inventory)
              ..where((t) => t.name.like(q) | t.partNumber.like(q))
              ..limit(AppConstants.searchQueryLimit))
            .get();
    return rows.map(InventoryItemModel.fromDb).toList();
  }

  @override
  Future<InventoryItemModel?> getById(int id) async {
    final row = await (_db.select(
      _db.inventory,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : InventoryItemModel.fromDb(row);
  }

  @override
  Future<InventoryItemModel?> getByBarcode(String barcode) async {
    final row = await (_db.select(
      _db.inventory,
    )..where((t) => t.barcode.equals(barcode))).getSingleOrNull();
    return row == null ? null : InventoryItemModel.fromDb(row);
  }

  @override
  Future<int> add(InventoryItemParams params) async {
    final id = await _db
        .into(_db.inventory)
        .insert(
          InventoryCompanion(
            name: Value(params.name),
            partNumber: Value(params.partNumber),
            barcode: Value(params.barcode),
            quantity: Value(params.quantity),
            minQuantity: Value(params.minQuantity),
            purchasePrice: Value(params.purchasePrice),
            sellingPrice: Value(params.sellingPrice),
            notes: Value(params.notes),
          ),
        );
    await _widgetSyncService?.syncWidget();
    return id;
  }

  @override
  Future<bool> updateItem(int id, InventoryItemParams params) async {
    final existing = await (_db.select(
      _db.inventory,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return false;
    final updated = await _db
        .update(_db.inventory)
        .replace(
          existing.copyWith(
            name: params.name,
            partNumber: Value(params.partNumber),
            barcode: Value(params.barcode),
            quantity: params.quantity,
            minQuantity: params.minQuantity,
            purchasePrice: params.purchasePrice,
            sellingPrice: params.sellingPrice,
            notes: Value(params.notes),
          ),
        );
    if (updated) {
      await _widgetSyncService?.syncWidget();
    }
    return updated;
  }

  @override
  Future<bool> deductStock(int id, int amount) async {
    final existing = await (_db.select(
      _db.inventory,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return false;
    final newQty = (existing.quantity - amount).clamp(
      0,
      AppConstants.maxStockQuantity,
    );
    final updated = await _db
        .update(_db.inventory)
        .replace(existing.copyWith(quantity: newQty));
    if (updated) {
      await _widgetSyncService?.syncWidget();
    }
    return updated;
  }

  @override
  Future<void> deleteItem(int id) async {
    await (_db.delete(_db.inventory)..where((t) => t.id.equals(id))).go();
    await _widgetSyncService?.syncWidget();
  }
}
