import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/debt_entity.dart';

abstract class DebtRepository {
  /// Watches customer debts, aggregated across all their repairs.
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts();

  /// Watches the complete payment history across the shop.
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory();

  /// Records a general payment towards a customer's total debt.
  Future<Either<Failure, void>> recordGeneralPayment(int customerId, double amount, String? notes);
}
