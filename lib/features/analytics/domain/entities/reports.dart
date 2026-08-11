import 'package:equatable/equatable.dart';

class RevenuePoint extends Equatable {
  const RevenuePoint({required this.period, required this.revenue});
  final DateTime period;
  final double revenue;

  @override
  List<Object?> get props => [period, revenue];
}

class RevenueReport extends Equatable {
  const RevenueReport({required this.points, required this.totalRevenue});
  final List<RevenuePoint> points;
  final double totalRevenue;

  @override
  List<Object?> get props => [points, totalRevenue];
}

class InventoryPerformanceItem extends Equatable {
  const InventoryPerformanceItem({
    required this.itemId,
    required this.itemName,
    required this.quantitySold,
    required this.revenueGenerated,
  });
  final int itemId;
  final String itemName;
  final int quantitySold;
  final double revenueGenerated;

  @override
  List<Object?> get props => [itemId, itemName, quantitySold, revenueGenerated];
}

class InventoryPerformanceReport extends Equatable {
  const InventoryPerformanceReport({required this.items});
  final List<InventoryPerformanceItem> items;

  @override
  List<Object?> get props => [items];
}

class CustomerActivityItem extends Equatable {
  const CustomerActivityItem({
    required this.customerId,
    required this.customerName,
    required this.totalSpent,
    required this.outstandingDebt,
    required this.repairCount,
  });
  final int customerId;
  final String customerName;
  final double totalSpent;
  final double outstandingDebt;
  final int repairCount;

  @override
  List<Object?> get props => [
        customerId,
        customerName,
        totalSpent,
        outstandingDebt,
        repairCount,
      ];
}

class CustomerActivityReport extends Equatable {
  const CustomerActivityReport({required this.customers});
  final List<CustomerActivityItem> customers;

  @override
  List<Object?> get props => [customers];
}
