import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {

  CustomerRepositoryImpl(this._db);
  final AppDatabase _db;

  CustomerEntity _toEntity(Customer row) {
    return CustomerEntity(
      id: row.id,
      name: row.name,
      phone: row.phone,
      address: row.address,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }

  @override
  Stream<Either<Failure, List<CustomerEntity>>> watchAll() {
    return (_db.select(_db.customers)
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch()
        .map((rows) => Right<Failure, List<CustomerEntity>>(rows.map(_toEntity).toList()))
        .handleError((error) => Left<Failure, List<CustomerEntity>>(DatabaseFailure(error.toString())));
  }

  @override
  Stream<Either<Failure, CustomerEntity?>> watchById(int id) {
    return (_db.select(_db.customers)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => Right<Failure, CustomerEntity?>(row == null ? null : _toEntity(row)))
        .handleError((error) => Left<Failure, CustomerEntity?>(DatabaseFailure(error.toString())));
  }

  @override
  Future<Either<Failure, List<CustomerEntity>>> search(String query) async {
    try {
      if (query.trim().isEmpty) {
        final rows = await (_db.select(_db.customers)..limit(AppConstants.searchQueryLimit)).get();
        return Right(rows.map(_toEntity).toList());
      }
      final q = '%${query.trim()}%';
      final rows = await (_db.select(_db.customers)
            ..where((t) => t.name.like(q) | t.phone.like(q))
            ..limit(AppConstants.searchQueryLimit))
          .get();
      return Right(rows.map(_toEntity).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerEntity?>> getById(int id) async {
    try {
      final row = await (_db.select(_db.customers)..where((t) => t.id.equals(id))).getSingleOrNull();
      return Right(row == null ? null : _toEntity(row));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> add(CustomerParams params) async {
    try {
      final id = await _db.into(_db.customers).insert(CustomersCompanion(
        name: Value(params.name),
        phone: Value(params.phone),
        address: Value(params.address),
        notes: Value(params.notes),
      ));
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> update(int id, CustomerParams params) async {
    try {
      final existing = await (_db.select(_db.customers)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null) return const Right(false);
      final updated = await _db.update(_db.customers).replace(existing.copyWith(
        name: params.name,
        phone: params.phone,
        address: Value(params.address),
        notes: Value(params.notes),
      ));
      return Right(updated);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await _db.transaction(() async {
        final repairs = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(id))).get();
        for (final r in repairs) {
          final parts = await (_db.select(_db.repairParts)..where((t) => t.repairId.equals(r.id))).get();
          for (final p in parts) {
            if (p.partId != null) {
              final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
              if (item != null) {
                final newQty = (item.quantity + p.quantity).clamp(0, AppConstants.maxStockQuantity);
                await _db.update(_db.inventory).replace(item.copyWith(quantity: newQty));
              }
            }
          }
        }
        await (_db.delete(_db.customers)..where((t) => t.id.equals(id))).go();
      });
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getDebt(int customerId) async {
    try {
      final repairs = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(customerId))).get();
      final debt = repairs.fold<double>(0, (sum, r) => sum + r.remainingAmount);
      return Right(debt);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CustomerRepairInfo>>> getCustomerRepairs(int customerId) async {
    try {
      final rows = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(customerId))).get();
      final list = rows.map((r) => CustomerRepairInfo(
        id: r.id,
        bikeModel: r.bikeModel,
        problemDescription: r.problemDescription,
        totalCost: r.totalCost,
        remainingAmount: r.remainingAmount,
        status: r.status,
      )).toList();
      return Right(list);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CustomerPaymentInfo>>> getCustomerPayments(int customerId) async {
    try {
      final rows = await (_db.select(_db.payments)..where((t) => t.customerId.equals(customerId))).get();
      final list = rows.map((p) => CustomerPaymentInfo(
        id: p.id,
        amount: p.amount,
        notes: p.notes,
        paymentDate: p.paymentDate,
      )).toList();
      return Right(list);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
