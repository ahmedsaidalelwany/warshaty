import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';

abstract class DebtRepository {
  /// Watches customer debts, aggregated across all their repairs.
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts();

  /// Watches the complete payment history across the shop.
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory();

  /// Watches all scheduled payments across the shop.
  Stream<Either<Failure, List<ScheduledPaymentEntity>>>
  watchScheduledPayments();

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

  Future<Either<Failure, List<ScheduledPaymentEntity>>>
  getScheduledPaymentsByCustomer(int customerId);

  Future<Either<Failure, void>> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  );

  Future<Either<Failure, void>> confirmScheduledPayment(int scheduledPaymentId);

  Future<Either<Failure, void>> deletePayment(int paymentId);
}
