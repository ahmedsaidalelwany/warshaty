import 'package:home_widget/home_widget.dart';
import 'package:warshaty/core/ports/widget_snapshot_port.dart';
import 'package:warshaty/core/services/widget_snapshot_model.dart';

/// Implementation of WidgetSnapshotPort using home_widget package.
class WidgetSnapshotServiceImpl implements WidgetSnapshotPort {
  static const String providerName = 'WarshatyWidgetProvider';

  @override
  Future<void> saveSnapshot(WorkshopWidgetSnapshot snapshot) async {
    try {
      await HomeWidget.saveWidgetData<String>(
        'workshop_snapshot',
        snapshot.toJson(),
      );
      await HomeWidget.saveWidgetData<double>('totalDebt', snapshot.totalDebt);
      await HomeWidget.saveWidgetData<double>(
        'todayRevenue',
        snapshot.todayRevenue,
      );
      await HomeWidget.saveWidgetData<int>(
        'customerCount',
        snapshot.customerCount,
      );
      await HomeWidget.saveWidgetData<int>(
        'activeOperations',
        snapshot.activeOperations,
      );
      await HomeWidget.saveWidgetData<int>(
        'overduePaymentsCount',
        snapshot.overduePaymentsCount,
      );
      await HomeWidget.saveWidgetData<int>(
        'lowStockCount',
        snapshot.lowStockCount,
      );
      await HomeWidget.saveWidgetData<double>(
        'nextPaymentAmount',
        snapshot.nextPaymentAmount,
      );
      await HomeWidget.saveWidgetData<String>(
        'nextPaymentDate',
        snapshot.nextPaymentDate?.toIso8601String() ?? '',
      );
      await HomeWidget.saveWidgetData<String>(
        'lastUpdated',
        snapshot.lastUpdated.toIso8601String(),
      );
      await HomeWidget.saveWidgetData<String>('locale', snapshot.locale);
    } catch (_) {
      // Infrastructure side effect failure must never throw or break caller
    }
  }

  @override
  Future<WorkshopWidgetSnapshot?> getSnapshot() async {
    try {
      final jsonStr =
          await HomeWidget.getWidgetData<String>('workshop_snapshot');
      if (jsonStr != null && jsonStr.isNotEmpty) {
        return WorkshopWidgetSnapshot.fromJson(jsonStr);
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> updateWidget() async {
    try {
      await HomeWidget.updateWidget(
        name: providerName,
        androidName: providerName,
      );
    } catch (_) {
      // Infrastructure side effect failure must never throw or break caller
    }
  }
}
