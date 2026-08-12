import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';

class CustomerFullProfileEntity {
  const CustomerFullProfileEntity({
    required this.customer,
    required this.repairs,
    required this.payments,
    required this.scheduledPayments,
  });

  final CustomerEntity customer;
  final List<RepairEntity> repairs;
  final List<PaymentRecord> payments;
  final List<ScheduledPaymentEntity> scheduledPayments;

  double get totalOperationValue =>
      repairs.fold<double>(0, (sum, repair) => sum + repair.totalCost);

  double get totalSpend => totalOperationValue;

  double get totalPaid =>
      payments.fold<double>(0, (sum, p) => sum + p.payment.amount);

  double get totalRemainingDebt =>
      (totalOperationValue - totalPaid).clamp(0.0, double.infinity);

  double get overdueAmount {
    return scheduledPayments
        .where((sp) => sp.computedStatus == PaymentScheduleStatus.overdue)
        .fold<double>(0, (sum, sp) => sum + sp.amount);
  }
}
