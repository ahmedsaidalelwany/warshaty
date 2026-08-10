import '../entities/dashboard_entity.dart';

abstract class DashboardRepository {
  /// Watches the aggregated dashboard summary containing active repairs, revenue, debts, and stock alerts.
  Stream<DashboardSummaryEntity> watchDashboardSummary();
}
