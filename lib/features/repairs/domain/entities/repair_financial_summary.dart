import 'package:warshaty/features/repairs/domain/entities/payment_status.dart';

class RepairFinancialSummary {
  const RepairFinancialSummary({
    required this.totalAmount,
    required this.paidAmount,
    required this.dueDate,
  });

  final double totalAmount;
  final double paidAmount;
  final DateTime? dueDate;

  double get remainingAmount =>
      (totalAmount - paidAmount).clamp(0.0, double.infinity);

  PaymentStatus get status {
    final remaining = remainingAmount;
    if (remaining <= 0) {
      return PaymentStatus.paid;
    }
    if (dueDate != null && DateTime.now().isAfter(dueDate!) && remaining > 0) {
      return PaymentStatus.overdue;
    }
    if (paidAmount > 0 && remaining > 0) {
      return PaymentStatus.partiallyPaid;
    }
    return PaymentStatus.unpaid;
  }
}
