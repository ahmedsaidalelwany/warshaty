import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._localDataSource);
  final InventoryLocalDataSource _localDataSource;

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> watchAll() {
    return _localDataSource
        .watchAll()
        .map(Right<Failure, List<InventoryItemEntity>>.new)
        .handleError(
          (error) => Left<Failure, List<InventoryItemEntity>>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Stream<Either<Failure, InventoryItemEntity?>> watchById(int id) {
    return _localDataSource
        .watchById(id)
        .map(Right<Failure, InventoryItemEntity?>.new)
        .handleError(
          (error) => Left<Failure, InventoryItemEntity?>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> search(
    String query,
  ) async {
    try {
      final models = await _localDataSource.search(query);
      return Right(models);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryItemEntity?>> getById(int id) async {
    try {
      final model = await _localDataSource.getById(id);
      return Right(model);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryItemEntity?>> getByBarcode(
    String barcode,
  ) async {
    try {
      final model = await _localDataSource.getByBarcode(barcode);
      return Right(model);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> add(InventoryItemParams params) async {
    try {
      final id = await _localDataSource.add(params);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> update(
    int id,
    InventoryItemParams params,
  ) async {
    try {
      final updated = await _localDataSource.updateItem(id, params);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deductStock(int id, int amount) async {
    try {
      final updated = await _localDataSource.deductStock(id, amount);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await _localDataSource.deleteItem(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
