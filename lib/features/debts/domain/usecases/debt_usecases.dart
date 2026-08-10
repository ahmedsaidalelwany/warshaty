
import '../entities/debt_entity.dart';
import '../repositories/debt_repository.dart';

class GetCustomerDebts {
  final DebtRepository _repository;
  GetCustomerDebts(this._repository);
  Stream<List<CustomerDebtSummary>> call() => _repository.watchCustomerDebts();
}

class GetPaymentsHistory {
  final DebtRepository _repository;
  GetPaymentsHistory(this._repository);
  Stream<List<PaymentRecord>> call() => _repository.watchPaymentsHistory();
}

class RecordGeneralPayment {
  final DebtRepository _repository;
  RecordGeneralPayment(this._repository);
  Future<void> call(int customerId, double amount, String? notes) => _repository.recordGeneralPayment(customerId, amount, notes);
}
