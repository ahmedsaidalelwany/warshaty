import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';

/// A port defining the notification-related operations required by the Domain layer.
/// This prevents the Domain from depending on concrete infrastructure (NotificationService)
/// or application-level orchestrators (NotificationCoordinator).
abstract class NotificationPort {
  /// Schedules a reminder for an unpaid debt.
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    DateTime scheduledDate,
  );

  /// Cancels a previously scheduled debt reminder.
  Future<void> cancelDebtReminder(int repairId);

  /// Shows an immediate alert when stock falls below minimum.
  Future<void> showLowStockAlert(InventoryItemEntity item);

  Future<void> schedulePaymentReminders(ScheduledPaymentEntity payment);
  Future<void> cancelPaymentReminders(int scheduledPaymentId);
  Future<void> showPaymentConfirmed(ScheduledPaymentEntity payment);
  Future<void> showPaymentCancelled(ScheduledPaymentEntity payment);
  Future<void> cancelAllNotifications();
  Future<void> cancelCustomerNotifications(int customerId);
  Future<void> reconcileNotifications();
}
