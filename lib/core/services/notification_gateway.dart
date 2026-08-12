import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';

class NotificationGateway implements NotificationPort {
  NotificationGateway(this._service);
  final NotificationService _service;

  @override
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    DateTime scheduledDate,
  ) async {
    await _service.scheduleDebtReminder(repair, scheduledDate);
  }

  @override
  Future<void> cancelDebtReminder(int repairId) async {
    await _service.cancelDebtReminder(repairId);
  }

  @override
  Future<void> showLowStockAlert(InventoryItemEntity item) async {
    await _service.showLowStockAlert(item);
  }

  @override
  Future<void> schedulePaymentReminders(ScheduledPaymentEntity payment) async {
    await _service.schedulePaymentReminders(payment);
  }

  @override
  Future<void> cancelPaymentReminders(int scheduledPaymentId) async {
    await _service.cancelPaymentReminders(scheduledPaymentId);
  }

  @override
  Future<void> showPaymentConfirmed(ScheduledPaymentEntity payment) async {
    await _service.showPaymentConfirmed(payment);
  }

  @override
  Future<void> showPaymentCancelled(ScheduledPaymentEntity payment) async {
    await _service.showPaymentCancelled(payment);
  }

  @override
  Future<void> cancelAllNotifications() async {
    await _service.cancelAllNotifications();
  }

  @override
  Future<void> cancelCustomerNotifications(int customerId) async {
    await _service.cancelCustomerNotifications(customerId);
  }

  @override
  Future<void> reconcileNotifications() async {
    // await _service.reconcileNotifications();
  }
}
