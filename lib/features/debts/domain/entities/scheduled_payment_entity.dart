import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';

class ScheduledPaymentEntity {
  const ScheduledPaymentEntity({
    required this.id,
    required this.customerId,
    this.repairId,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.notes,
  });

  final int id;
  final int customerId;
  final int? repairId;
  final double amount;
  final DateTime dueDate;
  final PaymentScheduleStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final String? notes;

  PaymentScheduleStatus get computedStatus {
    if (status == PaymentScheduleStatus.paid ||
        status == PaymentScheduleStatus.cancelled) {
      return status;
    }
    if (DateTime.now().isAfter(dueDate)) {
      return PaymentScheduleStatus.overdue;
    }
    return PaymentScheduleStatus.scheduled;
  }
}
