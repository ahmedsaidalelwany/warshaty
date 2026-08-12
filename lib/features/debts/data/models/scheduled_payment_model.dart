import 'package:drift/drift.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';

class ScheduledPaymentModel extends ScheduledPaymentEntity {
  const ScheduledPaymentModel({
    required super.id,
    required super.customerId,
    super.repairId,
    required super.amount,
    required super.dueDate,
    required super.status,
    required super.createdAt,
    super.paidAt,
    super.notes,
  });

  factory ScheduledPaymentModel.fromDb(ScheduledPayment dbModel) {
    return ScheduledPaymentModel(
      id: dbModel.id,
      customerId: dbModel.customerId,
      repairId: dbModel.repairId,
      amount: dbModel.amount,
      dueDate: dbModel.dueDate,
      status: PaymentScheduleStatus.fromString(dbModel.status),
      createdAt: dbModel.createdAt,
      paidAt: dbModel.paidAt,
      notes: dbModel.notes,
    );
  }
}
