import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

/// A port defining the notification-related operations required by the Domain layer.
/// This prevents the Domain from depending on concrete infrastructure (NotificationService)
/// or application-level orchestrators (NotificationCoordinator).
abstract class NotificationPort {
  /// Schedules a reminder for an unpaid debt.
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    String title,
    String body,
    DateTime scheduledDate,
  );

  /// Cancels a previously scheduled debt reminder.
  Future<void> cancelDebtReminder(int repairId);

  /// Shows an immediate alert that stock is running low.
  Future<void> showLowStockAlert(
    InventoryItemEntity item,
    String title,
    String body,
  );
}
