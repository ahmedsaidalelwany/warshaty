import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import '../datasources/debts_local_data_source.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/repositories/debt_repository.dart';

class DebtRepositoryImpl implements DebtRepository {
  final DebtsLocalDataSource _localDataSource;

  DebtRepositoryImpl(this._localDataSource);

  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts() {
    return _localDataSource.watchCustomerDebts()
        .map((models) => Right<Failure, List<CustomerDebtSummary>>(models))
        .handleError((error) => Left<Failure, List<CustomerDebtSummary>>(DatabaseFailure(error.toString())));
  }

  @override
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory() {
    return _localDataSource.watchPaymentsHistory()
        .map((models) => Right<Failure, List<PaymentRecord>>(models))
        .handleError((error) => Left<Failure, List<PaymentRecord>>(DatabaseFailure(error.toString())));
  }

  @override
  Future<Either<Failure, void>> recordGeneralPayment(int customerId, double amount, String? notes) async {
    try {
      await _localDataSource.recordGeneralPayment(customerId, amount, notes);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
