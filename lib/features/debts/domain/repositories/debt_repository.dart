import '../entities/debt_entity.dart';

abstract class DebtRepository {
  /// Watches customer debts, aggregated across all their repairs.
  Stream<List<CustomerDebtSummary>> watchCustomerDebts();

  /// Watches the complete payment history across the shop.
  Stream<List<PaymentRecord>> watchPaymentsHistory();

  /// Records a general payment towards a customer's total debt.
  Future<void> recordGeneralPayment(int customerId, double amount, String? notes);
}
