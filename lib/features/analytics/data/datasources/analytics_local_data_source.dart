import 'package:drift/drift.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';

abstract class AnalyticsLocalDataSource {
  Future<RevenueReport> getRevenueReport(DateRange range);
  Future<InventoryPerformanceReport> getInventoryPerformanceReport();
  Future<CustomerActivityReport> getCustomerActivityReport();
}

class AnalyticsLocalDataSourceImpl implements AnalyticsLocalDataSource {
  AnalyticsLocalDataSourceImpl(this._db);
  final AppDatabase _db;

  @override
  Future<RevenueReport> getRevenueReport(DateRange range) async {
    // Generate all months in the date range to ensure zero-revenue months are included.
    final start = DateTime(range.start.year, range.start.month);
    final end = DateTime(range.end.year, range.end.month);

    final allMonths = <DateTime>[];
    var current = start;
    while (current.compareTo(end) <= 0) {
      allMonths.add(current);
      // increment month
      var nextMonth = current.month + 1;
      var nextYear = current.year;
      if (nextMonth > 12) {
        nextMonth = 1;
        nextYear++;
      }
      current = DateTime(nextYear, nextMonth);
    }

    final startSec = range.start.millisecondsSinceEpoch ~/ 1000;
    final endSec = range.end.millisecondsSinceEpoch ~/ 1000;

    // Use customSelect to aggregate payments by year and month
    // paymentDate is stored as unix timestamp since we are using DateTimeColumn with drift default serialization (which stores it as unix timestamp if not configured otherwise, wait - drift stores datetime as unix epoch in seconds? Let's check drift docs. Drift stores it as integer unix epoch in seconds).

    // To be safe, we can just fetch all payments in the range and aggregate in Dart.
    // Given the expected scale (local workshop app), aggregating in Dart for a date range is extremely fast and completely avoids SQL dialect date function complexities.

    final payments =
        await (_db.select(_db.payments)..where(
              (tbl) =>
                  tbl.paymentDate.isBiggerOrEqualValue(range.start) &
                  tbl.paymentDate.isSmallerThanValue(range.end),
            ))
            .get();

    // Group by month
    final map = <DateTime, double>{};
    for (final month in allMonths) {
      map[month] = 0.0;
    }

    var totalRevenue = 0.0;
    for (final p in payments) {
      final pDate = p.paymentDate;
      final month = DateTime(pDate.year, pDate.month);
      // We only care about payments within the generated months, which they will be due to the where clause.
      if (map.containsKey(month)) {
        map[month] = map[month]! + p.amount;
      }
      totalRevenue += p.amount;
    }

    final points = allMonths
        .map((m) => RevenuePoint(period: m, revenue: map[m]!))
        .toList();
    // Sort chronological
    points.sort((a, b) => a.period.compareTo(b.period));

    return RevenueReport(points: points, totalRevenue: totalRevenue);
  }

  @override
  Future<InventoryPerformanceReport> getInventoryPerformanceReport() async {
    // Aggregate in SQL to avoid N+1 and row multiplication
    const query = '''
      SELECT 
        i.id AS itemId,
        i.name AS itemName,
        COALESCE(SUM(rp.quantity), 0) AS quantitySold,
        COALESCE(SUM(rp.quantity * rp.unit_price), 0) AS revenueGenerated
      FROM inventory i
      INNER JOIN repair_parts rp ON i.id = rp.part_id
      GROUP BY i.id, i.name
      ORDER BY revenueGenerated DESC, itemName ASC
    ''';

    final result = await _db.customSelect(query).get();

    final items = result.map((row) {
      return InventoryPerformanceItem(
        itemId: row.read<int>('itemId'),
        itemName: row.read<String>('itemName'),
        quantitySold: row.read<int>('quantitySold'),
        revenueGenerated: row.read<double>('revenueGenerated'),
      );
    }).toList();

    return InventoryPerformanceReport(items: items);
  }

  @override
  Future<CustomerActivityReport> getCustomerActivityReport() async {
    // Aggregate total spent (from payments) and repair info (from repairs) without multiplication
    const query = '''
      SELECT 
        c.id AS customerId,
        c.name AS customerName,
        COALESCE(p.totalSpent, 0) AS totalSpent,
        COALESCE(r.repairCount, 0) AS repairCount,
        COALESCE(r.totalCost, 0) AS totalCost,
        COALESCE(r.totalPaid, 0) AS totalPaid
      FROM customers c
      LEFT JOIN (
        SELECT customer_id, SUM(amount) AS totalSpent
        FROM payments
        GROUP BY customer_id
      ) p ON p.customer_id = c.id
      LEFT JOIN (
        SELECT customer_id, COUNT(id) AS repairCount, SUM(total_cost) AS totalCost, SUM(paid_amount) AS totalPaid
        FROM repairs
        GROUP BY customer_id
      ) r ON r.customer_id = c.id
      ORDER BY totalSpent DESC, repairCount DESC, customerName ASC
    ''';

    final result = await _db.customSelect(query).get();

    final customers = result.map((row) {
      final totalCost = row.read<double>('totalCost');
      final totalPaid = row.read<double>('totalPaid');

      // Calculate outstanding debt using exact same clamping logic as CustomerDebtSummary
      var outstandingDebt = totalCost - totalPaid;
      if (outstandingDebt < 0) {
        outstandingDebt = 0.0;
      }

      return CustomerActivityItem(
        customerId: row.read<int>('customerId'),
        customerName: row.read<String>('customerName'),
        totalSpent: row.read<double>('totalSpent'),
        outstandingDebt: outstandingDebt,
        repairCount: row.read<int>('repairCount'),
      );
    }).toList();

    return CustomerActivityReport(customers: customers);
  }
}
