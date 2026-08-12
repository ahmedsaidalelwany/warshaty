import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/customers/data/datasources/customers_local_data_source.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl(this._localDataSource);
  final CustomersLocalDataSource _localDataSource;

  @override
  Stream<Either<Failure, List<CustomerEntity>>> watchAll() {
    return _localDataSource
        .watchAll()
        .map(Right<Failure, List<CustomerEntity>>.new)
        .handleError(
          (error) => Left<Failure, List<CustomerEntity>>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Stream<Either<Failure, CustomerEntity?>> watchById(int id) {
    return _localDataSource
        .watchById(id)
        .map(Right<Failure, CustomerEntity?>.new)
        .handleError(
          (error) =>
              Left<Failure, CustomerEntity?>(DatabaseFailure(error.toString())),
        );
  }

  @override
  Future<Either<Failure, List<CustomerEntity>>> search(String query) async {
    try {
      final models = await _localDataSource.search(query);
      return Right(models);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerEntity?>> getById(int id) async {
    try {
      final model = await _localDataSource.getById(id);
      return Right(model);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> add(CustomerParams params) async {
    try {
      final id = await _localDataSource.add(params);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> update(int id, CustomerParams params) async {
    try {
      final updated = await _localDataSource.update(id, params);
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await _localDataSource.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getDebt(int customerId) async {
    try {
      final debt = await _localDataSource.getDebt(customerId);
      return Right(debt);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CustomerRepairInfo>>> getCustomerRepairs(
    int customerId,
  ) async {
    try {
      final repairs = await _localDataSource.getCustomerRepairs(customerId);
      return Right(repairs);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CustomerPaymentInfo>>> getCustomerPayments(
    int customerId,
  ) async {
    try {
      final payments = await _localDataSource.getCustomerPayments(customerId);
      return Right(payments);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
