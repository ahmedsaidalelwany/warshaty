import 'package:warshaty/core/ports/notification_port.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

class FakeNotificationService implements NotificationPort {
  final List<Map<String, dynamic>> scheduledDebts = [];
  final List<int> cancelledDebts = [];
  final List<InventoryItemEntity> lowStockAlerts = [];
  final List<RepairEntity> repairStatusAlerts = [];

  bool shouldThrow = false;

  Future<void> init(String defaultTimeZone) async {}

  @override
  Future<void> cancelDebtReminder(int repairId) async {
    if (shouldThrow) throw Exception('Notification plugin error');
    cancelledDebts.add(repairId);
    scheduledDebts.removeWhere((e) => e['repair'].id == repairId);
  }

  @override
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    String title,
    String body,
    DateTime dueDate,
  ) async {
    if (shouldThrow) throw Exception('Notification plugin error');
    // Replicates the 'do not schedule if past' rule for tests
    if (dueDate.isBefore(DateTime.now()) ||
        dueDate.isAtSameMomentAs(DateTime.now())) {
      return;
    }

    // Remove old ones like the real behavior
    scheduledDebts.removeWhere((e) => e['repair'].id == repair.id);

    scheduledDebts.add({
      'repair': repair,
      'title': title,
      'body': body,
      'dueDate': dueDate,
    });
  }

  @override
  Future<void> showLowStockAlert(
    InventoryItemEntity item,
    String title,
    String body,
  ) async {
    if (shouldThrow) throw Exception('Notification plugin error');
    lowStockAlerts.add(item);
  }

  Future<void> showRepairStatus(
    RepairEntity repair,
    String title,
    String body,
  ) async {
    if (shouldThrow) throw Exception('Notification plugin error');
    repairStatusAlerts.add(repair);
  }
}
