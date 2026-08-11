import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/debt_entity.dart';
import '../repositories/debt_repository.dart';

class GetCustomerDebts implements StreamUseCase<List<CustomerDebtSummary>, NoParams> {
  final DebtRepository _repository;
  GetCustomerDebts(this._repository);
  
  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> call(NoParams params) {
    return _repository.watchCustomerDebts();
  }
}

class GetPaymentsHistory implements StreamUseCase<List<PaymentRecord>, NoParams> {
  final DebtRepository _repository;
  GetPaymentsHistory(this._repository);
  
  @override
  Stream<Either<Failure, List<PaymentRecord>>> call(NoParams params) {
    return _repository.watchPaymentsHistory();
  }
}

class RecordGeneralPaymentParams {
  final int customerId;
  final double amount;
  final String? notes;

  const RecordGeneralPaymentParams({
    required this.customerId,
    required this.amount,
    this.notes,
  });
}

class RecordGeneralPayment implements UseCase<void, RecordGeneralPaymentParams> {
  final DebtRepository _repository;
  RecordGeneralPayment(this._repository);
  
  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) {
    return _repository.recordGeneralPayment(params.customerId, params.amount, params.notes);
  }
}
