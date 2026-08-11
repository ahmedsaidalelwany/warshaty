import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._db);
  final AppDatabase _db;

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
  Stream<Either<Failure, List<InventoryItemEntity>>> watchAll() {
    return (_db.select(_db.inventory)
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch()
        .map((rows) => Right<Failure, List<InventoryItemEntity>>(rows.map(_toEntity).toList()))
        .handleError((Object e) => Left<Failure, List<InventoryItemEntity>>(DatabaseFailure(e.toString())));
  }

  @override
  Stream<Either<Failure, InventoryItemEntity?>> watchById(int id) {
    return (_db.select(_db.inventory)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => Right<Failure, InventoryItemEntity?>(row == null ? null : _toEntity(row)))
        .handleError((Object e) => Left<Failure, InventoryItemEntity?>(DatabaseFailure(e.toString())));
  }

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> search(String query) async {
    try {
      if (query.trim().isEmpty) {
        final rows = await (_db.select(_db.inventory)..limit(AppConstants.searchQueryLimit)).get();
        return Right(rows.map(_toEntity).toList());
      }
      final q = '%${query.trim()}%';
      final rows = await (_db.select(_db.inventory)
            ..where((t) => t.name.like(q) | t.partNumber.like(q))
            ..limit(AppConstants.searchQueryLimit))
          .get();
      return Right(rows.map(_toEntity).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryItemEntity?>> getById(int id) async {
    try {
      final row = await (_db.select(_db.inventory)..where((t) => t.id.equals(id))).getSingleOrNull();
      return Right(row == null ? null : _toEntity(row));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> add(InventoryItemParams params) async {
    try {
      final id = await _db.into(_db.inventory).insert(InventoryCompanion(
        name: Value(params.name),
        partNumber: Value(params.partNumber),
        quantity: Value(params.quantity),
        minQuantity: Value(params.minQuantity),
        purchasePrice: Value(params.purchasePrice),
        sellingPrice: Value(params.sellingPrice),
        notes: Value(params.notes),
      ));
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> update(int id, InventoryItemParams params) async {
    try {
      final existing = await (_db.select(_db.inventory)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null) return const Right(false);
      final success = await _db.update(_db.inventory).replace(existing.copyWith(
        name: params.name,
        partNumber: Value(params.partNumber),
        quantity: params.quantity,
        minQuantity: params.minQuantity,
        purchasePrice: params.purchasePrice,
        sellingPrice: params.sellingPrice,
        notes: Value(params.notes),
      ));
      return Right(success);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deductStock(int id, int amount) async {
    try {
      return await _db.transaction(() async {
        final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (item == null || item.quantity < amount) return const Right(false);
        await _db.update(_db.inventory).replace(item.copyWith(
          quantity: item.quantity - amount,
        ));
        return const Right(true);
      });
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await _db.transaction(() async {
        await (_db.update(_db.repairParts)..where((t) => t.partId.equals(id)))
            .write(const RepairPartsCompanion(partId: Value(null)));
        await (_db.delete(_db.inventory)..where((t) => t.id.equals(id))).go();
      });
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
