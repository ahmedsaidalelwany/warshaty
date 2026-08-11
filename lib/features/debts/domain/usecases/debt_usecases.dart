import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class GetCustomerDebts implements StreamUseCase<List<CustomerDebtSummary>, NoParams> {
  GetCustomerDebts(this._repository);
  final DebtRepository _repository;
  
  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> call(NoParams params) {
    return _repository.watchCustomerDebts();
  }
}

class GetPaymentsHistory implements StreamUseCase<List<PaymentRecord>, NoParams> {
  GetPaymentsHistory(this._repository);
  final DebtRepository _repository;
  
  @override
  Stream<Either<Failure, List<PaymentRecord>>> call(NoParams params) {
    return _repository.watchPaymentsHistory();
  }
}

class RecordGeneralPaymentParams {

  const RecordGeneralPaymentParams({
    required this.customerId,
    required this.amount,
    this.notes,
  });
  final int customerId;
  final double amount;
  final String? notes;
}

class RecordGeneralPayment implements UseCase<void, RecordGeneralPaymentParams> {
  RecordGeneralPayment(this._repository);
  final DebtRepository _repository;
  
  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) {
    return _repository.recordGeneralPayment(params.customerId, params.amount, params.notes);
  }
}

class GetPaymentsByCustomer implements UseCase<List<PaymentRecord>, int> {
  GetPaymentsByCustomer(this._repository);
  final DebtRepository _repository;
  
  @override
  Future<Either<Failure, List<PaymentRecord>>> call(int customerId) {
    return _repository.getPaymentsByCustomer(customerId);
  }
}
