import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/debts/data/datasources/debts_local_data_source.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class DebtRepositoryImpl implements DebtRepository {
  DebtRepositoryImpl(this._localDataSource);
  final DebtsLocalDataSource _localDataSource;

  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts() {
    return _localDataSource
        .watchCustomerDebts()
        .map(Right<Failure, List<CustomerDebtSummary>>.new)
        .handleError(
          (error) => Left<Failure, List<CustomerDebtSummary>>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory() {
    return _localDataSource
        .watchPaymentsHistory()
        .map(Right<Failure, List<PaymentRecord>>.new)
        .handleError(
          (error) => Left<Failure, List<PaymentRecord>>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>>
  watchScheduledPayments() {
    return _localDataSource
        .watchScheduledPayments()
        .map(Right<Failure, List<ScheduledPaymentEntity>>.new)
        .handleError(
          (error) => Left<Failure, List<ScheduledPaymentEntity>>(
            DatabaseFailure(error.toString()),
          ),
        );
  }

  @override
  Future<Either<Failure, void>> recordGeneralPayment(
    int customerId,
    double amount,
    String? notes,
  ) async {
    try {
      await _localDataSource.recordGeneralPayment(customerId, amount, notes);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PaymentRecord>>> getPaymentsByCustomer(
    int customerId,
  ) async {
    try {
      final payments = await _localDataSource.getPaymentsByCustomer(customerId);
      return Right(payments);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ScheduledPaymentEntity>>>
  getScheduledPaymentsByCustomer(int customerId) async {
    try {
      final payments = await _localDataSource.getScheduledPaymentsByCustomer(
        customerId,
      );
      return Right(payments);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  ) async {
    try {
      await _localDataSource.schedulePayment(
        customerId,
        repairId,
        amount,
        dueDate,
        notes,
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> confirmScheduledPayment(
    int scheduledPaymentId,
  ) async {
    try {
      await _localDataSource.confirmScheduledPayment(scheduledPaymentId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePayment(int paymentId) async {
    try {
      await _localDataSource.deletePayment(paymentId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
