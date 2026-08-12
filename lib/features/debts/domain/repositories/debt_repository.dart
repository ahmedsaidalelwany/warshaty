import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';

abstract class DebtRepository {
  /// Watches customer debts, aggregated across all their repairs.
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts();

  /// Watches the complete payment history across the shop.
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory();

  /// Records a general payment towards a customer's total debt.
  Future<Either<Failure, void>> recordGeneralPayment(
    int customerId,
    double amount,
    String? notes,
  );

  /// Gets all payments made by a specific customer.
  Future<Either<Failure, List<PaymentRecord>>> getPaymentsByCustomer(
    int customerId,
  );
}
