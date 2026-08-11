import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:flutter/foundation.dart';

abstract class NotificationService {
  Future<void> init(String defaultTimeZone);
  
  Future<void> scheduleDebtReminder(RepairEntity repair, String title, String body, DateTime dueDate);
  Future<void> cancelDebtReminder(int repairId);
  
  Future<void> showLowStockAlert(InventoryItemEntity item, String title, String body);
  Future<void> showRepairStatus(RepairEntity repair, String title, String body);
}

class NotificationServiceImpl implements NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  late String _timeZone;

  static const String channelIdDebt = 'debt_due';
  static const String channelNameDebt = 'Debt Reminders';
  static const String channelDescDebt = 'Notifications for unpaid repair balances';

  static const String channelIdStock = 'low_stock';
  static const String channelNameStock = 'Low Stock Alerts';
  static const String channelDescStock = 'Alerts for inventory items falling below minimum stock';

  static const String channelIdRepair = 'repair_status';
  static const String channelNameRepair = 'Repair Status';
  static const String channelDescRepair = 'Updates on repair readiness or delays';

  // Deterministic IDs
  @visibleForTesting
  int getDebtId(int repairId) => 1000000000 + repairId;
  @visibleForTesting
  int getStockId(int itemId) => 2000000000 + itemId;
  @visibleForTesting
  int getRepairId(int repairId) => 3000000000 + repairId;

  @override
  Future<void> init(String defaultTimeZone) async {
    if (_initialized) return;
    _timeZone = defaultTimeZone;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_timeZone));

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );
    await _plugin.initialize(settings: initializationSettings);
    
    // Request Android 13+ permissions if needed
    if (!kIsWeb) {
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestExactAlarmsPermission();
    }
    _initialized = true;
  }

  @override
  Future<void> cancelDebtReminder(int repairId) async {
    await _plugin.cancel(id: getDebtId(repairId));
  }

  @override
  Future<void> scheduleDebtReminder(RepairEntity repair, String title, String body, DateTime dueDate) async {
    final tzDate = tz.TZDateTime.from(dueDate, tz.local);
    // User requested: do NOT schedule if dueDate <= now.
    if (tzDate.isBefore(tz.TZDateTime.now(tz.local)) || tzDate.isAtSameMomentAs(tz.TZDateTime.now(tz.local))) {
      return;
    }

    await _plugin.zonedSchedule(
      id: getDebtId(repair.id),
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelIdDebt,
          channelNameDebt,
          channelDescription: channelDescDebt,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> showLowStockAlert(InventoryItemEntity item, String title, String body) async {
    await _plugin.show(
      id: getStockId(item.id),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelIdStock,
          channelNameStock,
          channelDescription: channelDescStock,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  @override
  Future<void> showRepairStatus(RepairEntity repair, String title, String body) async {
    await _plugin.show(
      id: getRepairId(repair.id),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelIdRepair,
          channelNameRepair,
          channelDescription: channelDescRepair,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
