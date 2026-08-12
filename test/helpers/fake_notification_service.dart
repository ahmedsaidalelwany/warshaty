import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

class FakeNotificationService implements NotificationPort {
  bool didScheduleDebtReminder = false;
  bool didCancelDebtReminder = false;
  bool didShowLowStockAlert = false;
  bool didSchedulePayment = false;
  bool didCancelPayment = false;
  bool didCancelAll = false;
  bool didCancelCustomer = false;

  bool shouldThrow = false;
  List<InventoryItemEntity> lowStockAlerts = [];

  @override
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    DateTime scheduledDate,
  ) async {
    if (shouldThrow) throw Exception();
    didScheduleDebtReminder = true;
  }

  @override
  Future<void> cancelDebtReminder(int repairId) async {
    if (shouldThrow) throw Exception();
    didCancelDebtReminder = true;
  }

  @override
  Future<void> showLowStockAlert(InventoryItemEntity item) async {
    if (shouldThrow) throw Exception();
    didShowLowStockAlert = true;
    lowStockAlerts.add(item);
  }

  @override
  Future<void> schedulePaymentReminders(ScheduledPaymentEntity payment) async {
    didSchedulePayment = true;
  }

  @override
  Future<void> cancelPaymentReminders(int scheduledPaymentId) async {
    didCancelPayment = true;
  }

  @override
  Future<void> showPaymentConfirmed(ScheduledPaymentEntity payment) async {}

  @override
  Future<void> showPaymentCancelled(ScheduledPaymentEntity payment) async {}

  @override
  Future<void> cancelAllNotifications() async {
    didCancelAll = true;
  }

  @override
  Future<void> cancelCustomerNotifications(int customerId) async {
    didCancelCustomer = true;
  }

  @override
  Future<void> reconcileNotifications() async {}
}
