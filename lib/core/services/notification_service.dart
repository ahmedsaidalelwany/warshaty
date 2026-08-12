import 'package:flutter/foundation.dart';
import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/entities/payment_schedule_status.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/l10n/app_localizations.dart';
import 'package:warshaty/core/database/app_database.dart';

abstract class NotificationService {
  Future<void> init(String defaultTimeZone);

  Future<void> scheduleDebtReminder(RepairEntity repair, DateTime dueDate);
  Future<void> cancelDebtReminder(int repairId);

  Future<void> showLowStockAlert(InventoryItemEntity item);
  Future<void> showRepairStatus(RepairEntity repair, String title, String body);

  Future<void> schedulePaymentReminders(ScheduledPaymentEntity payment);
  Future<void> cancelPaymentReminders(int scheduledPaymentId);
  Future<void> showPaymentConfirmed(ScheduledPaymentEntity payment);
  Future<void> showPaymentCancelled(ScheduledPaymentEntity payment);
  Future<void> cancelAllNotifications();
  Future<void> cancelCustomerNotifications(int customerId);
  Future<void> reconcileNotifications();
}

class NotificationServiceImpl implements NotificationService {
  final StorageService _storageService;
  final AppDatabase _db;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  late String _timeZone;

  NotificationServiceImpl(this._storageService, this._db);

  Future<AppLocalizations> get _l10n async {
    final langCode = _storageService.locale == 'ar' ? 'ar' : 'en';
    return await AppLocalizations.delegate.load(Locale(langCode));
  }

  Future<String> _getCustomerName(int customerId) async {
    try {
      final query = _db.select(_db.customers)
        ..where((t) => t.id.equals(customerId));
      final customer = await query.getSingleOrNull();
      return customer?.name ?? "Customer";
    } catch (_) {
      return "Customer";
    }
  }

  static const String channelIdDebt = 'debt_due';
  static const String channelNameDebt = 'Debt Reminders';
  static const String channelDescDebt =
      'Notifications for unpaid repair balances';

  static const String channelIdStock = 'low_stock';
  static const String channelNameStock = 'Low Stock Alerts';
  static const String channelDescStock =
      'Alerts for inventory items falling below minimum stock';

  static const String channelIdRepair = 'repair_status';
  static const String channelNameRepair = 'Repair Status';
  static const String channelDescRepair =
      'Updates on repair readiness or delays';

  // Deterministic IDs
  @visibleForTesting
  int getDebtId(int repairId) => 100000000 + repairId;
  @visibleForTesting
  int getStockId(int itemId) => 200000000 + itemId;
  @visibleForTesting
  int getRepairId(int repairId) => 300000000 + repairId;

  int getPaymentReminderId(int id) => 400000000 + id;
  int getPaymentDueId(int id) => 500000000 + id;
  int getPaymentOverdueId(int id) => 600000000 + id;
  int getPaymentStatusId(int id) => 700000000 + id;

  @override
  Future<void> init(String defaultTimeZone) async {
    if (_initialized) return;
    _timeZone = defaultTimeZone;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_timeZone));

    const initializationSettingsAndroid = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initializationSettingsDarwin = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );
    await _plugin.initialize(settings: initializationSettings);

    if (!kIsWeb) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
    _initialized = true;
  }

  @override
  Future<void> cancelDebtReminder(int repairId) async {
    await _plugin.cancel(id: getDebtId(repairId));
  }

  @override
  Future<void> scheduleDebtReminder(
    RepairEntity repair,
    DateTime dueDate,
  ) async {
    final tzDate = tz.TZDateTime.from(dueDate, tz.local);
    if (tzDate.isBefore(tz.TZDateTime.now(tz.local)) ||
        tzDate.isAtSameMomentAs(tz.TZDateTime.now(tz.local))) {
      return;
    }
    final l10n = await _l10n;
    await _plugin.zonedSchedule(
      id: getDebtId(repair.id),
      title: l10n.debtNotifications,
      body: "${repair.customer.name} - ${repair.remainingAmount}",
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
  Future<void> showLowStockAlert(InventoryItemEntity item) async {
    final l10n = await _l10n;
    await _plugin.show(
      id: getStockId(item.id),
      title: l10n.lowStockAlertTitle,
      body: l10n.lowStockAlertBody(item.name, item.quantity.toString()),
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
  Future<void> showRepairStatus(
    RepairEntity repair,
    String title,
    String body,
  ) async {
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

  @override
  Future<void> schedulePaymentReminders(ScheduledPaymentEntity payment) async {
    final l10n = await _l10n;
    final customerName = await _getCustomerName(payment.customerId);

    // Cancel old ones just in case
    await cancelPaymentReminders(payment.id);

    // 1 Day before (Reminder)
    final reminderDate = tz.TZDateTime.from(
      payment.dueDate.subtract(const Duration(days: 1)),
      tz.local,
    );
    if (reminderDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _plugin.zonedSchedule(
        id: getPaymentReminderId(payment.id),
        title: l10n.paymentReminderTitle,
        body: l10n.paymentReminderBody(
          payment.amount.toStringAsFixed(2),
          customerName,
        ),
        scheduledDate: reminderDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelIdDebt,
            channelNameDebt,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }

    // Due today (At exactly the due date)
    final dueDate = tz.TZDateTime.from(payment.dueDate, tz.local);
    if (dueDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _plugin.zonedSchedule(
        id: getPaymentDueId(payment.id),
        title: l10n.paymentDueTodayTitle,
        body: l10n.paymentDueTodayBody(
          payment.amount.toStringAsFixed(2),
          customerName,
        ),
        scheduledDate: dueDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelIdDebt,
            channelNameDebt,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }

    // Overdue (1 Day after)
    final overdueDate = tz.TZDateTime.from(
      payment.dueDate.add(const Duration(days: 1)),
      tz.local,
    );
    if (overdueDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _plugin.zonedSchedule(
        id: getPaymentOverdueId(payment.id),
        title: l10n.paymentOverdueTitle,
        body: l10n.paymentOverdueBody(
          payment.amount.toStringAsFixed(2),
          customerName,
        ),
        scheduledDate: overdueDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelIdDebt,
            channelNameDebt,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancelPaymentReminders(int scheduledPaymentId) async {
    await _plugin.cancel(id: getPaymentReminderId(scheduledPaymentId));
    await _plugin.cancel(id: getPaymentDueId(scheduledPaymentId));
    await _plugin.cancel(id: getPaymentOverdueId(scheduledPaymentId));
  }

  @override
  Future<void> showPaymentConfirmed(ScheduledPaymentEntity payment) async {
    final l10n = await _l10n;
    final customerName = await _getCustomerName(payment.customerId);
    await _plugin.show(
      id: getPaymentStatusId(payment.id),
      title: l10n.paymentConfirmed, // we have paymentConfirmed
      body: "${payment.amount.toStringAsFixed(2)} - $customerName",
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelIdDebt,
          channelNameDebt,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  @override
  Future<void> showPaymentCancelled(ScheduledPaymentEntity payment) async {
    // optional
  }

  @override
  Future<void> reconcileNotifications() async {
    try {
      final payments = await _db.select(_db.scheduledPayments).get();
      for (final p in payments) {
        if (p.status == 'scheduled' || p.status == 'overdue') {
          final entity = ScheduledPaymentEntity(
            id: p.id,
            customerId: p.customerId,
            repairId: p.repairId,
            amount: p.amount,
            dueDate: p.dueDate,
            status: PaymentScheduleStatus.values.firstWhere(
              (e) => e.name == p.status,
              orElse: () => PaymentScheduleStatus.scheduled,
            ),
            createdAt: p.createdAt,
            paidAt: p.paidAt,
            notes: p.notes,
          );
          await schedulePaymentReminders(entity);
        }
      }
    } catch (_) {}
  }

  @override
  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  @override
  Future<void> cancelCustomerNotifications(int customerId) async {
    try {
      final query = _db.select(_db.scheduledPayments)
        ..where((t) => t.customerId.equals(customerId));
      final payments = await query.get();
      for (final p in payments) {
        await cancelPaymentReminders(p.id);
      }
    } catch (_) {}
  }
}
