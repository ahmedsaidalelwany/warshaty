
import '../../../repairs/domain/entities/repair_entity.dart';

class DashboardSummaryEntity {
  final List<RepairEntity> activeRepairs;
  final double todayRevenue;
  final double totalUnpaidDebt;
  final int lowStockAlerts;
  
  const DashboardSummaryEntity({
    required this.activeRepairs,
    required this.todayRevenue,
    required this.totalUnpaidDebt,
    required this.lowStockAlerts,
  });
}
