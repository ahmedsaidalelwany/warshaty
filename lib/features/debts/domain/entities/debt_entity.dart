import '../../../customers/domain/entities/customer_entity.dart';
import '../../../repairs/domain/entities/repair_entity.dart';

/// Summarizes a customer's total debt (cost vs paid) across all their repairs.
class CustomerDebtSummary {
  final CustomerEntity customer;
  final double totalDebt;
  final double totalPaid;

  const CustomerDebtSummary({
    required this.customer,
    required this.totalDebt,
    required this.totalPaid,
  });

  double get remainingBalance => (totalDebt - totalPaid).clamp(0.0, double.infinity);
}

/// Represents a combined payment record linked to a customer and its associated repair (if any).
class PaymentRecord {
  final PaymentEntity payment;
  final CustomerEntity customer;
  final RepairEntity? repair;

  const PaymentRecord({
    required this.payment,
    required this.customer,
    this.repair,
  });
}
