import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/analytics/data/datasources/analytics_local_data_source.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';

void main() {
  late AppDatabase db;
  late AnalyticsLocalDataSourceImpl dataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = AnalyticsLocalDataSourceImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Revenue Report Boundary Enforcement', () {
    test('enforces inclusive start and exclusive end boundary', () async {
      // Setup range: Jan 1, 2023 to Feb 1, 2023
      final startDate = DateTime(2023, 1, 1);
      final endDate = DateTime(2023, 2, 1);
      final range = DateRange(start: startDate, end: endDate);

      // 1. Seed customer and repair
      final customerId = await db.into(db.customers).insert(CustomersCompanion(
        name: const Value('Test Customer'),
        phone: const Value('123456789'),
        createdAt: Value(DateTime.now()),
      ));

      final repairId = await db.into(db.repairs).insert(RepairsCompanion(
        customerId: Value(customerId),
        bikeModel: const Value('Yamaha'),
        problemDescription: const Value('Fix'),
        createdAt: Value(DateTime.now()),
        status: const Value('pending'),
        laborCost: const Value(0),
        totalCost: const Value(0),
        remainingAmount: const Value(0),
      ));

      // 2. Seed payments
      // Payment 1: Exactly at startDate -> INCLUDED
      await db.into(db.payments).insert(PaymentsCompanion(
        customerId: Value(customerId),
        repairId: Value(repairId),
        amount: const Value(10.0),
        paymentDate: Value(startDate),
      ));

      // Payment 2: Between boundaries -> INCLUDED
      await db.into(db.payments).insert(PaymentsCompanion(
        customerId: Value(customerId),
        repairId: Value(repairId),
        amount: const Value(20.0),
        paymentDate: Value(DateTime(2023, 1, 15)),
      ));

      // Payment 3: Exactly at endDate -> EXCLUDED
      await db.into(db.payments).insert(PaymentsCompanion(
        customerId: Value(customerId),
        repairId: Value(repairId),
        amount: const Value(100.0),
        paymentDate: Value(endDate),
      ));

      // Payment 4: Before startDate -> EXCLUDED
      await db.into(db.payments).insert(PaymentsCompanion(
        customerId: Value(customerId),
        repairId: Value(repairId),
        amount: const Value(200.0),
        paymentDate: Value(DateTime(2022, 12, 31, 23, 59, 59)),
      ));

      // Payment 5: After endDate -> EXCLUDED
      await db.into(db.payments).insert(PaymentsCompanion(
        customerId: Value(customerId),
        repairId: Value(repairId),
        amount: const Value(400.0),
        paymentDate: Value(DateTime(2023, 2, 2)),
      ));

      // Fetch report
      final report = await dataSource.getRevenueReport(range);

      // Only Payment 1 (10.0) and Payment 2 (20.0) should be included. Total: 30.0
      expect(report.totalRevenue, 30.0);

      // Verify zero-revenue month backfilling
      // range is Jan 1 to Feb 1. So months to include are Jan and Feb.
      // Wait, February is included in the backfilling?
      // The logic in AnalyticsLocalDataSourceImpl does:
      // while (current.compareTo(end) <= 0)
      // Since current will be Feb 1, and end is Feb 1, it will be included in the points.
      expect(report.points.length, 2); 
      
      // Jan has 30.0
      expect(report.points[0].period.month, 1);
      expect(report.points[0].revenue, 30.0);
      
      // Feb has 0.0 because the Feb 1 payment was excluded by the < endDate boundary,
      // but the month itself is generated in the `allMonths` list.
      expect(report.points[1].period.month, 2);
      expect(report.points[1].revenue, 0.0);
    });
  });
}
