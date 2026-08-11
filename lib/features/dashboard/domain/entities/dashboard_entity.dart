
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

class DashboardSummaryEntity {
  
  const DashboardSummaryEntity({
    required this.activeRepairs,
    required this.todayRevenue,
    required this.totalUnpaidDebt,
    required this.lowStockAlerts,
  });
  final List<RepairEntity> activeRepairs;
  final double todayRevenue;
  final double totalUnpaidDebt;
  final int lowStockAlerts;
}
