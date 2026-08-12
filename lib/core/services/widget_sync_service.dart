import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/ports/widget_snapshot_port.dart';
import 'package:warshaty/core/services/widget_snapshot_model.dart';

/// Service responsible for querying database state and refreshing the widget snapshot.
class WidgetSyncService {
  final AppDatabase _db;
  final WidgetSnapshotPort _snapshotPort;

  WidgetSyncService(this._db, this._snapshotPort);

  Future<void> syncWidget({String? locale}) async {
    try {
      final now = DateTime.now();
      final startOfToday = DateTime(now.year, now.month, now.day);

      // 1. Total Debt & Active Operations
      final repairs = await _db.select(_db.repairs).get();
      double totalDebt = 0.0;
      int activeOperations = 0;
      for (final r in repairs) {
        totalDebt += (r.totalCost - r.paidAmount).clamp(0.0, 999999999.0);
        if (r.status != 'completed' &&
            r.status != 'delivered' &&
            r.status != 'cancelled') {
          activeOperations++;
        }
      }

      // 2. Today's Revenue
      final payments = await _db.select(_db.payments).get();
      double todayRevenue = 0.0;
      for (final p in payments) {
        if (p.paymentDate.year == now.year &&
            p.paymentDate.month == now.month &&
            p.paymentDate.day == now.day) {
          todayRevenue += p.amount;
        }
      }

      // 3. Customer Count
      final customers = await _db.select(_db.customers).get();
      final customerCount = customers.length;

      // 4. Scheduled Payments & Overdue
      final scheduled = await _db.select(_db.scheduledPayments).get();
      final pendingScheduled =
          scheduled
              .where((s) => s.status != 'paid' && s.status != 'cancelled')
              .toList();

      int overdueCount = 0;
      for (final s in pendingScheduled) {
        if (s.dueDate.isBefore(startOfToday)) {
          overdueCount++;
        }
      }

      final upcomingScheduled =
          pendingScheduled
              .where((s) => !s.dueDate.isBefore(startOfToday))
              .toList()
            ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

      double nextPaymentAmt = 0.0;
      DateTime? nextPaymentDt;
      if (upcomingScheduled.isNotEmpty) {
        nextPaymentAmt = upcomingScheduled.first.amount;
        nextPaymentDt = upcomingScheduled.first.dueDate;
      } else if (pendingScheduled.isNotEmpty) {
        pendingScheduled.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        nextPaymentAmt = pendingScheduled.first.amount;
        nextPaymentDt = pendingScheduled.first.dueDate;
      }

      // 5. Low Stock Count
      final inventory = await _db.select(_db.inventory).get();
      int lowStockCount = 0;
      for (final item in inventory) {
        if (item.quantity <= item.minQuantity) {
          lowStockCount++;
        }
      }

      final snapshot = WorkshopWidgetSnapshot(
        totalDebt: totalDebt,
        todayRevenue: todayRevenue,
        customerCount: customerCount,
        activeOperations: activeOperations,
        overduePaymentsCount: overdueCount,
        lowStockCount: lowStockCount,
        nextPaymentAmount: nextPaymentAmt,
        nextPaymentDate: nextPaymentDt,
        lastUpdated: now,
        locale: locale ?? 'ar',
      );

      await _snapshotPort.saveSnapshot(snapshot);
      await _snapshotPort.updateWidget();
    } catch (_) {
      // Safe side-effect: failure here must never bubble up or break DB operations
    }
  }

  Future<void> resetWidget({String? locale}) async {
    try {
      final snapshot = WorkshopWidgetSnapshot.empty(locale: locale ?? 'ar');
      await _snapshotPort.saveSnapshot(snapshot);
      await _snapshotPort.updateWidget();
    } catch (_) {}
  }
}
