import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

/// Concrete implementation of NotificationPort.
/// Bridges the Domain layer to the Application/Infrastructure notification services.
class NotificationGateway implements NotificationPort {
  NotificationGateway(this._service);
  final NotificationService _service;

  @override
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    String title,
    String body,
    DateTime scheduledDate,
  ) async {
    await _service.scheduleDebtReminder(repair, title, body, scheduledDate);
  }

  @override
  Future<void> cancelDebtReminder(int repairId) async {
    await _service.cancelDebtReminder(repairId);
  }

  @override
  Future<void> showLowStockAlert(
    InventoryItemEntity item,
    String title,
    String body,
  ) async {
    await _service.showLowStockAlert(item, title, body);
  }
}
