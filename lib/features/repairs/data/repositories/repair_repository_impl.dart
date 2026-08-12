import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/repairs/data/datasources/repairs_local_data_source.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class RepairRepositoryImpl implements RepairRepository {
  RepairRepositoryImpl(this._localDataSource);
  final RepairsLocalDataSource _localDataSource;

  @override
  Stream<Either<Failure, List<RepairEntity>>> watchAll() {
    return _localDataSource
        .watchAll()
        .map(Right<Failure, List<RepairEntity>>.new)
        .handleError(
          (error) => Left<Failure, List<RepairEntity>>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Stream<Either<Failure, RepairEntity?>> watchById(int id) {
    return _localDataSource
        .watchById(id)
        .map(Right<Failure, RepairEntity?>.new)
        .handleError(
          (error) =>
              Left<Failure, RepairEntity?>(DatabaseFailure(error.toString())),
        );
  }

  @override
  Future<Either<Failure, RepairEntity?>> getById(int id) async {
    try {
      final model = await _localDataSource.getById(id);
      return Right(model);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> add(RepairParams params) async {
    try {
      final id = await _localDataSource.add(params);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> createRepairWithDetails(
    RepairParams repair,
    List<AddRepairPartParams> parts,
    double initialPayment,
  ) async {
    try {
      final id = await _localDataSource.createRepairWithDetails(
        repair,
        parts,
        initialPayment,
      );
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> update(int id, RepairParams params) async {
    try {
      final updated = await _localDataSource.updateItem(id, params);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addPart(
    int repairId,
    int partId,
    int quantity,
    double unitPrice,
  ) async {
    try {
      await _localDataSource.addPart(repairId, partId, quantity, unitPrice);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removePart(int repairPartId) async {
    try {
      await _localDataSource.removePart(repairPartId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addPayment(
    int repairId,
    int customerId,
    double amount,
    String? notes,
  ) async {
    try {
      await _localDataSource.addPayment(repairId, customerId, amount, notes);
      return const Right(null);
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

  @override
  Future<Either<Failure, List<RepairEntity>>> getRepairsByCustomer(
    int customerId,
  ) async {
    try {
      final repairs = await _localDataSource.getRepairsByCustomer(customerId);
      return Right(repairs);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
