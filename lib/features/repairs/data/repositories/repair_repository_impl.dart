import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';
import '../datasources/repairs_local_data_source.dart';

class RepairRepositoryImpl implements RepairRepository {
  final RepairsLocalDataSource _localDataSource;

  RepairRepositoryImpl(this._localDataSource);

  @override
  Stream<Either<Failure, List<RepairEntity>>> watchAll() {
    return _localDataSource.watchAll()
        .map((models) => Right<Failure, List<RepairEntity>>(models))
        .handleError((error) => Left<Failure, List<RepairEntity>>(DatabaseFailure(error.toString())));
  }

  @override
  Stream<Either<Failure, RepairEntity?>> watchById(int id) {
    return _localDataSource.watchById(id)
        .map((model) => Right<Failure, RepairEntity?>(model))
        .handleError((error) => Left<Failure, RepairEntity?>(DatabaseFailure(error.toString())));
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
  Future<Either<Failure, int>> createRepairWithDetails(RepairParams repair, List<AddRepairPartParams> parts, double initialPayment) async {
    try {
      final id = await _localDataSource.createRepairWithDetails(repair, parts, initialPayment);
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
  Future<Either<Failure, void>> addPart(int repairId, int partId, int quantity, double unitPrice) async {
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
  Future<Either<Failure, void>> addPayment(int repairId, int customerId, double amount, String? notes) async {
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
}
